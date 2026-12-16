
class AuthService {
  // Menyimpan data akun sementara
  static final Map<String, Map<String, String>> akun = {};

  // Menyimpan pengguna yang sedang login
  static String? namaPengguna;
  static String? emailPengguna;

  // Fungsi daftar akun
  Future<String> register(
    String nama,
    String email,
    String password,
  ) async {
    await Future.delayed(const Duration(seconds: 1));

    email = email.trim().toLowerCase();

    if (akun.containsKey(email)) {
      return 'Email sudah terdaftar';
    }

    akun[email] = {
      'nama': nama.trim(),
      'email': email,
      'password': password,
    };

    return 'Berhasil';
  }

  // Fungsi login
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    email = email.trim().toLowerCase();

    if (!akun.containsKey(email)) {
      return false;
    }

    final dataAkun = akun[email]!;

    if (dataAkun['password'] == password) {
      namaPengguna = dataAkun['nama'];
      emailPengguna = dataAkun['email'];

      return true;
    }

    return false;
  }

  // Fungsi logout
  void logout() {
    namaPengguna = null;
    emailPengguna = null;
  }
}
