
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

// ================= MODEL TUGAS =================

class DataTugas {
  String id;
  String nama;
  String matkul;
  String kategori;
  String prioritas;
  String status;
  DateTime deadline;

  DataTugas({
    required this.id,
    required this.nama,
    required this.matkul,
    required this.kategori,
    required this.prioritas,
    required this.status,
    required this.deadline,
  });
}

// ================= MODEL PENGINGAT CUSTOM =================

class DataPengingatCustom {
  String id;
  String judul;
  DateTime tanggal;
  TimeOfDay waktu;
  bool aktif;

  DataPengingatCustom({
    required this.id,
    required this.judul,
    required this.tanggal,
    required this.waktu,
    this.aktif = true,
  });
}

// ================= HOME PAGE =================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  StreamSubscription? tugasSubscription;
  final TaskService taskService = TaskService();
  int halaman = 0;
  String filter = 'Semua';

  bool pengingatH3 = true;
  bool pengingatH1 = true;
  bool pengingat2Jam = true;

//=====================================
@override
void initState() {
  super.initState();

  tugasSubscription = taskService.ambilTugas().listen((snapshot) {
    final tugasDariFirebase = snapshot.docs.map((doc) {
      final data = doc.data();

      return DataTugas(
        id: doc.id,
        nama: data['nama'] ?? '',
        matkul: data['matkul'] ?? '',
        kategori: data['kategori'] ?? '',
        prioritas: data['prioritas'] ?? '',
        status: data['status'] ?? 'Belum Dikerjakan',
        deadline: (data['deadline'] as Timestamp).toDate(),
      );
    }).toList();

    if (!mounted) return;

    setState(() {
      daftarTugas
        ..clear()
        ..addAll(tugasDariFirebase);
    });
  });
}

//====================================

@override
void dispose() {
  tugasSubscription?.cancel();
  super.dispose();
}



  final List<DataPengingatCustom> daftarPengingatCustom = [];

  final List<DataTugas> daftarTugas = [];

  final List<String> kategori = [
    'Individu',
    'Kelompok',
    'Praktikum',
    'Kuis',
    'Proyek Akhir',
    'Tugas Rutin',
  ];

  Color warnaPrioritas(String nilai) {
    switch (nilai) {
      case 'Urgent':
        return Colors.red;
      case 'High':
        return Colors.orange;
      case 'Medium':
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  String tanggal(DateTime tgl) {
    return '${tgl.day}/${tgl.month}/${tgl.year}';
  }

  int get totalTugas => daftarTugas.length;

  int get tugasBelum =>
      daftarTugas.where((t) => t.status == 'Belum Dikerjakan').length;

  int get tugasProses =>
      daftarTugas.where((t) => t.status == 'Dalam Proses').length;

  int get tugasSelesai =>
      daftarTugas.where((t) => t.status == 'Selesai').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TaskMate',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF146C66),
          ),
        ),
        actions: [
          if (halaman == 0)
            const Padding(
              padding: EdgeInsets.only(right: 18),
              child: Icon(
                Icons.notifications_none,
                color: Color(0xFF146C66),
                size: 27,
              ),
            ),
        ],
      ),
      body: halaman == 0
          ? dashboard()
          : halaman == 1
              ? halamanTugas()
              : halaman == 2
                  ? halamanPengingat()
                  : halamanProfil(),
      floatingActionButton: halaman == 0 || halaman == 1
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF146C66),
              foregroundColor: Colors.white,
              onPressed: () => bukaForm(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: halaman,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF146C66),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            halaman = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Tugas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Pengingat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // ================= DASHBOARD =================

  Widget dashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Halo, ${AuthService.namaPengguna ?? 'Mahasiswa'}! 👋',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ayo selesaikan tugasmu tepat waktu.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF146C66),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Atur Tugas Lebih Mudah!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Jangan sampai ada deadline yang terlewat.',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 15),
                Icon(
                  Icons.assignment_turned_in,
                  color: Colors.white,
                  size: 40,
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Ringkasan Tugas',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: kartuRingkasan(
                  'Total Tugas',
                  totalTugas,
                  Icons.assignment,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: kartuRingkasan(
                  'Belum Selesai',
                  tugasBelum,
                  Icons.pending_actions,
                  Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: kartuRingkasan(
                  'Dalam Proses',
                  tugasProses,
                  Icons.autorenew,
                  Colors.purple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: kartuRingkasan(
                  'Selesai',
                  tugasSelesai,
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tugas Terdekat',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    halaman = 1;
                  });
                },
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (daftarTugas.isEmpty)
            const Text('Belum ada tugas.')
          else
            ...daftarTugas.take(3).map((t) => kartuTugas(t)),
        ],
      ),
    );
  }

  // ================= KARTU RINGKASAN =================

  Widget kartuRingkasan(
    String judul,
    int jumlah,
    IconData ikon,
    Color warna,
  ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warna, size: 27),
          const SizedBox(height: 13),
          Text(
            '$jumlah',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            judul,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ================= HALAMAN TUGAS =================

  Widget halamanTugas() {
    final hasilFilter = daftarTugas.where((t) {
      if (filter == 'Semua') return true;
      return t.kategori == filter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 15, 20, 10),
          child: Text(
            'Semua Tugas',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            children: ['Semua', ...kategori].map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(item),
                  selected: filter == item,
                  selectedColor: const Color(0xFFB9E2DC),
                  onSelected: (_) {
                    setState(() {
                      filter = item;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: hasilFilter.isEmpty
              ? const Center(child: Text('Tidak ada tugas.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: hasilFilter.length,
                  itemBuilder: (context, index) {
                    return kartuTugas(hasilFilter[index]);
                  },
                ),
        ),
      ],
    );
  }

  // ================= KARTU TUGAS =================

  Widget kartuTugas(DataTugas tugas) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 78,
            decoration: BoxDecoration(
              color: warnaPrioritas(tugas.prioritas),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tugas.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tugas.matkul,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 7),
                Text(
                  '${tugas.kategori} • ${tanggal(tugas.deadline)}',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 7),
                Text(
                  '${tugas.prioritas} • ${tugas.status}',
                  style: TextStyle(
                    fontSize: 12,
                    color: warnaPrioritas(tugas.prioritas),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (pilihan) {
              if (pilihan == 'Edit') {
                bukaForm(tugas: tugas);
              } else if (pilihan == 'Hapus') {
                hapusTugas(tugas);
              } else {
                setState(() {
                  tugas.status = pilihan;
                });
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'Edit',
                child: Text('Edit Tugas'),
              ),
              const PopupMenuItem(
                value: 'Hapus',
                child: Text('Hapus Tugas'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'Belum Dikerjakan',
                child: Text('Belum Dikerjakan'),
              ),
              const PopupMenuItem(
                value: 'Dalam Proses',
                child: Text('Dalam Proses'),
              ),
              const PopupMenuItem(
                value: 'Selesai',
                child: Text('Selesai'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= FORM TAMBAH DAN EDIT TUGAS =================

  
Future<void> bukaForm({DataTugas? tugas}) async {
  final hasil = await showDialog<DataTugas>(
    context: context,
    builder: (context) => FormTugasDialog(tugas: tugas),
  );

  if (!mounted || hasil == null) return;

  try {
    final data = {
      'nama': hasil.nama,
      'matkul': hasil.matkul,
      'kategori': hasil.kategori,
      'prioritas': hasil.prioritas,
      'status': hasil.status,
      'deadline': Timestamp.fromDate(hasil.deadline),
    };

    await taskService.simpanTugas(hasil.id, data);

    if (!mounted) return;

    setState(() {
      if (tugas == null) {
        daftarTugas.add(hasil);
      } else {
        final index = daftarTugas.indexWhere(
          (t) => t.id == tugas.id,
        );

        if (index != -1) {
          daftarTugas[index] = hasil;
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tugas berhasil disimpan')),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal menyimpan tugas: $e')),
    );
  }
}


  // ================= HAPUS TUGAS =================

  void hapusTugas(DataTugas tugas) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus Tugas?'),
      content: Text(
        'Apakah kamu yakin ingin menghapus ${tugas.nama}?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(dialogContext);

            try {
              await taskService.hapusTugas(tugas.id);

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tugas berhasil dihapus'),
                ),
              );
            } catch (e) {
              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Gagal menghapus tugas: $e'),
                ),
              );
            }
          },
          child: const Text(
            'Hapus',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
   );
  }

  // ================= HALAMAN PENGINGAT =================

  Widget halamanPengingat() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Pengaturan Pengingat',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          'Atur kapan TaskMate mengingatkan deadline tugasmu.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 25),
        pengingatCard(
          '3 Hari Sebelum Deadline',
          'Pengingat H-3',
          Icons.calendar_today,
          pengingatH3,
          (value) => setState(() => pengingatH3 = value),
        ),
        pengingatCard(
          '1 Hari Sebelum Deadline',
          'Pengingat H-1',
          Icons.event,
          pengingatH1,
          (value) => setState(() => pengingatH1 = value),
        ),
        pengingatCard(
          '2 Jam Sebelum Deadline',
          'Pengingat 2 Jam',
          Icons.alarm,
          pengingat2Jam,
          (value) => setState(() => pengingat2Jam = value),
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pengingat Custom',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: () => tambahPengingatCustom(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF146C66),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Buat pengingat dengan tanggal dan jam sesuai keinginanmu.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 15),
        if (daftarPengingatCustom.isEmpty)
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.notifications_off_outlined,
                  size: 40,
                  color: Colors.grey,
                ),
                SizedBox(height: 10),
                Text(
                  'Belum ada pengingat custom.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        else
          ...daftarPengingatCustom.map((item) {
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(
                  Icons.notifications_active,
                  color: item.aktif
                      ? const Color(0xFF146C66)
                      : Colors.grey,
                ),
                title: Text(
                  item.judul,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${tanggal(item.tanggal)} • ${item.waktu.format(context)}\n'
                  '${item.aktif ? 'Aktif' : 'Nonaktif'}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (pilihan) {
                    if (pilihan == 'Edit') {
                      tambahPengingatCustom(pengingat: item);
                    } else if (pilihan == 'Hapus') {
                      hapusPengingatCustom(item);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'Edit',
                      child: Text('Edit Pengingat'),
                    ),
                    PopupMenuItem(
                      value: 'Hapus',
                      child: Text('Hapus Pengingat'),
                    ),
                  ],
                ),
                onTap: () {
                  setState(() {
                    item.aktif = !item.aktif;
                  });
                },
              ),
            );
          }),
      ],
    );
  }

  // ================= FORM PENGINGAT CUSTOM =================

  Future<void> tambahPengingatCustom({
    DataPengingatCustom? pengingat,
  }) async {
    final hasil = await showDialog<DataPengingatCustom>(
      context: context,
      builder: (context) {
        return FormPengingatDialog(pengingat: pengingat);
      },
    );

    if (!mounted || hasil == null) return;

    setState(() {
      if (pengingat == null) {
        daftarPengingatCustom.add(hasil);
      } else {
        final index = daftarPengingatCustom.indexWhere(
          (item) => item.id == pengingat.id,
        );

        if (index != -1) {
          daftarPengingatCustom[index] = hasil;
        }
      }
    });
  }

  // ================= HAPUS PENGINGAT CUSTOM =================

  void hapusPengingatCustom(DataPengingatCustom pengingat) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pengingat?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus "${pengingat.judul}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                daftarPengingatCustom.removeWhere(
                  (item) => item.id == pengingat.id,
                );
              });
              Navigator.pop(dialogContext);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // ================= KARTU PENGINGAT OTOMATIS =================

  Widget pengingatCard(
    String judul,
    String subjudul,
    IconData ikon,
    bool aktif,
    ValueChanged<bool> onChanged,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      child: SwitchListTile(
        secondary: Icon(
          ikon,
          color: const Color(0xFF146C66),
        ),
        title: Text(
          judul,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subjudul),
        value: aktif,
        activeThumbColor: const Color(0xFF146C66),
        onChanged: onChanged,
      ),
    );
  }

 
  // ================= HALAMAN PROFIL =================

  Widget halamanProfil() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),

        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFFB9E2DC),
          child: Icon(
            Icons.person,
            size: 55,
            color: Color(0xFF146C66),
          ),
        ),

        const SizedBox(height: 15),

        Center(
          child: Text(
            AuthService.namaPengguna ?? 'Mahasiswa',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Center(
          child: Text(
            AuthService.emailPengguna ?? '-',
            style: const TextStyle(color: Colors.grey),
          ),
        ),

        const SizedBox(height: 35),

        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('Nama Pengguna'),
          subtitle: Text(
            AuthService.namaPengguna ?? 'Mahasiswa',
          ),
        ),

        const Divider(),

        ListTile(
          leading: const Icon(Icons.email_outlined),
          title: const Text('Email'),
          subtitle: Text(
            AuthService.emailPengguna ?? '-',
          ),
        ),

        const Divider(),

        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Tentang TaskMate'),
          subtitle: Text(
            'Aplikasi Penjadwalan Tugas Mahasiswa',
          ),
        ),

        const SizedBox(height: 30),

        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () async {
              await AuthService().logout();

              if (!mounted) return;

              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),
        ),
      ],
    );
  }

}

// ================= FORM TUGAS =================

class FormTugasDialog extends StatefulWidget {
  final DataTugas? tugas;

  const FormTugasDialog({super.key, this.tugas});

  @override
  State<FormTugasDialog> createState() => _FormTugasDialogState();
}

class _FormTugasDialogState extends State<FormTugasDialog> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController namaController;
  late TextEditingController matkulController;

  String kategori = 'Individu';
  String prioritas = 'Medium';
  DateTime deadline = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();

    namaController = TextEditingController(
      text: widget.tugas?.nama ?? '',
    );

    matkulController = TextEditingController(
      text: widget.tugas?.matkul ?? '',
    );

    kategori = widget.tugas?.kategori ?? 'Individu';
    prioritas = widget.tugas?.prioritas ?? 'Medium';
    deadline = widget.tugas?.deadline ?? deadline;
  }

  @override
  void dispose() {
    namaController.dispose();
    matkulController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.tugas == null ? 'Tambah Tugas' : 'Edit Tugas',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Tugas',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tugas harus diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: matkulController,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Mata kuliah harus diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                ),
                items: [
                  'Individu',
                  'Kelompok',
                  'Praktikum',
                  'Kuis',
                  'Proyek Akhir',
                  'Tugas Rutin',
                ].map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      kategori = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: prioritas,
                decoration: const InputDecoration(
                  labelText: 'Prioritas',
                ),
                items: ['Urgent', 'High', 'Medium', 'Low'].map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      prioritas = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 15),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Deadline'),
                subtitle: Text(
                  '${deadline.day}/${deadline.month}/${deadline.year}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final pilih = await showDatePicker(
                    context: context,
                    initialDate: deadline,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2035),
                  );

                  if (pilih != null && mounted) {
                    setState(() {
                      deadline = pilih;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;

            final hasil = DataTugas(
              id: widget.tugas?.id ??
                  DateTime.now().microsecondsSinceEpoch.toString(),
              nama: namaController.text.trim(),
              matkul: matkulController.text.trim(),
              kategori: kategori,
              prioritas: prioritas,
              status: widget.tugas?.status ?? 'Belum Dikerjakan',
              deadline: deadline,
            );

            Navigator.pop(context, hasil);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// ================= FORM PENGINGAT CUSTOM =================

class FormPengingatDialog extends StatefulWidget {
  final DataPengingatCustom? pengingat;

  const FormPengingatDialog({
    super.key,
    this.pengingat,
  });

  @override
  State<FormPengingatDialog> createState() =>
      _FormPengingatDialogState();
}

class _FormPengingatDialogState extends State<FormPengingatDialog> {
  late TextEditingController judulController;

  late DateTime tanggalPilih;
  late TimeOfDay waktuPilih;

  @override
  void initState() {
    super.initState();

    judulController = TextEditingController(
      text: widget.pengingat?.judul ?? '',
    );

    tanggalPilih = widget.pengingat?.tanggal ??
        DateTime.now().add(const Duration(days: 1));

    waktuPilih = widget.pengingat?.waktu ??
        const TimeOfDay(hour: 8, minute: 0);
  }

  @override
  void dispose() {
    judulController.dispose();
    super.dispose();
  }

  String formatTanggal(DateTime tanggal) {
    return '${tanggal.day}/${tanggal.month}/${tanggal.year}';
  }

  Future<void> pilihTanggal() async {
    final sekarang = DateTime.now();

    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggalPilih.isBefore(sekarang)
          ? DateTime(sekarang.year, sekarang.month, sekarang.day)
          : tanggalPilih,
      firstDate: DateTime(sekarang.year, sekarang.month, sekarang.day),
      lastDate: DateTime(2035),
    );

    if (hasil != null && mounted) {
      setState(() {
        tanggalPilih = hasil;
      });
    }
  }

  Future<void> pilihJam() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: waktuPilih,
    );

    if (hasil != null && mounted) {
      setState(() {
        waktuPilih = hasil;
      });
    }
  }

  void simpanPengingat() {
    if (judulController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama pengingat harus diisi.'),
        ),
      );
      return;
    }

    final waktuLengkap = DateTime(
      tanggalPilih.year,
      tanggalPilih.month,
      tanggalPilih.day,
      waktuPilih.hour,
      waktuPilih.minute,
    );

    if (waktuLengkap.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal dan jam harus lebih dari sekarang.'),
        ),
      );
      return;
    }

    final hasil = DataPengingatCustom(
      id: widget.pengingat?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      judul: judulController.text.trim(),
      tanggal: tanggalPilih,
      waktu: waktuPilih,
      aktif: widget.pengingat?.aktif ?? true,
    );

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.pengingat == null
            ? 'Tambah Pengingat'
            : 'Edit Pengingat',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: judulController,
              decoration: const InputDecoration(
                labelText: 'Nama Pengingat',
                hintText: 'Contoh: Belajar Flutter',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.calendar_month,
                color: Color(0xFF146C66),
              ),
              title: const Text('Tanggal'),
              subtitle: Text(formatTanggal(tanggalPilih)),
              onTap: pilihTanggal,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.access_time,
                color: Color(0xFF146C66),
              ),
              title: const Text('Jam'),
              subtitle: Text(waktuPilih.format(context)),
              onTap: pilihJam,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: simpanPengingat,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF146C66),
            foregroundColor: Colors.white,
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
