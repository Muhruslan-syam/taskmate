
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VerificationPage extends StatefulWidget {
  final String email;

  const VerificationPage({
    super.key,
    required this.email,
  });

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  bool sedangMemeriksa = false;
  bool sedangMengirim = false;

  Future<void> periksaVerifikasi() async {
    setState(() => sedangMemeriksa = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Sesi pendaftaran tidak ditemukan.');
      }

      await user.reload();

      final userTerbaru = FirebaseAuth.instance.currentUser;

      if (userTerbaru != null && userTerbaru.emailVerified) {
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email berhasil diverifikasi! Silakan login.'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/',
          (route) => false,
        );
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email belum diverifikasi. Silakan cek email kamu.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memeriksa verifikasi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMemeriksa = false);
      }
    }
  }

  Future<void> kirimUlangEmail() async {
    setState(() => sedangMengirim = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Sesi pendaftaran tidak ditemukan.');
      }

      await user.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email verifikasi berhasil dikirim ulang.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim email: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMengirim = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 85,
                    color: Color(0xFF00BFC8),
                  ),
                  const SizedBox(height: 25),

                  const Text(
                    'Verifikasi Email',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Kami telah mengirim tautan verifikasi ke alamat email:',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    widget.email,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00BFC8),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Silakan buka email kamu dan tekan tautan verifikasi. Periksa juga folder Spam jika email tidak ditemukan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: sedangMemeriksa
                          ? null
                          : periksaVerifikasi,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00BFC8),
                        foregroundColor: Colors.white,
                      ),
                      child: sedangMemeriksa
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('SAYA SUDAH VERIFIKASI'),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextButton(
                    onPressed:
                        sedangMengirim ? null : kirimUlangEmail,
                    child: sedangMengirim
                        ? const CircularProgressIndicator()
                        : const Text('Kirim Ulang Email Verifikasi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
