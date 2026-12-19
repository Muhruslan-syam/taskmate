
const { setGlobalOptions } = require("firebase-functions");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const logger = require("firebase-functions/logger");

initializeApp();

const db = getFirestore();
const messaging = getMessaging();

setGlobalOptions({
  maxInstances: 10,
  region: "asia-southeast1",
});

exports.kirimPengingatOtomatis = onSchedule(
  {
    schedule: "every 1 minutes",
    timeZone: "Asia/Jakarta",
    maxInstances: 1,
  },
  async () => {
    const sekarang = Timestamp.now();

    const hasil = await db
      .collectionGroup("reminders")
      .where("aktif", "==", true)
      .where("waktu", "<=", sekarang)
      .get();

    if (hasil.empty) {
      logger.info("Belum ada pengingat yang jatuh tempo.");
      return;
    }

    for (const dokumen of hasil.docs) {
      const data = dokumen.data();
      const reminderRef = dokumen.ref;

      // Mengunci pengingat agar tidak terkirim berulang.
      const bolehKirim = await db.runTransaction(async (tx) => {
        const terbaru = await tx.get(reminderRef);

        if (!terbaru.exists) return false;

        const isi = terbaru.data();

        if (
          isi.aktif !== true ||
          isi.terkirim === true ||
          isi.status === "mengirim"
        ) {
          return false;
        }

        tx.update(reminderRef, {
          status: "mengirim",
        });

        return true;
      });

      if (!bolehKirim) continue;

      try {
        // Mendapatkan dokumen pengguna pemilik pengingat.
        const userRef = reminderRef.parent.parent;

        if (!userRef) {
          throw new Error("Dokumen pengguna tidak ditemukan.");
        }

        const tokenSnapshot = await userRef
          .collection("fcm_tokens")
          .get();

        if (tokenSnapshot.empty) {
          await reminderRef.update({
            status: "menunggu",
          });

          logger.warn("FID pengguna belum tersedia.");
          continue;
        }

        let berhasil = 0;

        for (const tokenDoc of tokenSnapshot.docs) {
          const fid = tokenDoc.data().installationId;

          if (!fid) continue;

          try {
            await messaging.send({
              fid: fid,
              notification: {
                title: "Pengingat TaskMate",
                body: data.judul || "Ada pengingat untuk kamu!",
              },
            });

            berhasil++;
          } catch (error) {
            logger.error("Gagal mengirim notifikasi:", error);
          }
        }

        if (berhasil > 0) {
          await reminderRef.update({
            aktif: false,
            terkirim: true,
            status: "terkirim",
            terkirimPada: Timestamp.now(),
          });

          logger.info(`Pengingat berhasil dikirim: ${data.judul}`);
        } else {
          await reminderRef.update({
            status: "menunggu",
          });
        }
      } catch (error) {
        logger.error("Kesalahan memproses pengingat:", error);

        await reminderRef.update({
          status: "menunggu",
        });
      }
    }
  }
);
