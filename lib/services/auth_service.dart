
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? namaPengguna;
  static String? emailPengguna;

  // Fungsi daftar akun
  Future<String> register(
    String nama,
    String email,
    String password,
  ) async {
    try {
      if (nama.trim().isEmpty ||
          email.trim().isEmpty ||
          password.isEmpty) {
        return 'Semua kolom harus diisi';
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

      await credential.user!.updateDisplayName(nama.trim());

      // Mengirim email verifikasi
      await credential.user!.sendEmailVerification();

      

      return 'Berhasil';
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Email sudah terdaftar';
        case 'invalid-email':
          return 'Format email tidak valid';
        case 'weak-password':
          return 'Password terlalu lemah';
        case 'network-request-failed':
          return 'Periksa koneksi internet';
        default:
          return 'Gagal mendaftar: ${e.message}';
      }
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  // Fungsi login
  Future<bool> login(String email, String password) async {
    try {
      if (email.trim().isEmpty || password.isEmpty) {
        return false;
      }

      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

      await credential.user!.reload();

      final user = _auth.currentUser;

      // Akun harus memverifikasi email terlebih dahulu
      if (user == null || !user.emailVerified) {
        await _auth.signOut();
        return false;
      }

      namaPengguna = user.displayName;
      emailPengguna = user.email;

      return true;
    } on FirebaseAuthException {
      return false;
    } catch (e) {
      return false;
    }
  }

  // Fungsi logout
  Future<void> logout() async {
    namaPengguna = null;
    emailPengguna = null;

    await _auth.signOut();
  }
}
