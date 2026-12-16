import '../services/auth_service.dart';

import 'package:flutter/material.dart';

// MODEL TUGAS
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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int halaman = 0;
  String filter = 'Semua';

  bool pengingatH3 = true;
  bool pengingatH1 = true;
  bool pengingat2Jam = true;

  bool pengingatCustomAktif = false;

  TimeOfDay waktuCustom = const TimeOfDay(hour: 8, minute: 0);

  final List<DataTugas> daftarTugas = [
    DataTugas(
      id: '1',
      nama: 'Membuat Laporan Database',
      matkul: 'Basis Data',
      kategori: 'Individu',
      prioritas: 'Urgent',
      status: 'Belum Dikerjakan',
      deadline: DateTime.now().add(const Duration(days: 1)),
    ),
    DataTugas(
      id: '2',
      nama: 'Project Aplikasi Flutter',
      matkul: 'Pemrograman Mobile',
      kategori: 'Proyek Akhir',
      prioritas: 'High',
      status: 'Dalam Proses',
      deadline: DateTime.now().add(const Duration(days: 3)),
    ),
    DataTugas(
      id: '3',
      nama: 'Mengerjakan Kuis',
      matkul: 'Pemrograman Java',
      kategori: 'Kuis',
      prioritas: 'Medium',
      status: 'Selesai',
      deadline: DateTime.now().add(const Duration(days: 5)),
    ),
  ];

  final List<String> kategori = [
    'Individu',
    'Kelompok',
    'Praktikum',
    'Kuis',
    'Proyek Akhir',
    'Tugas Rutin',
  ];

  final List<String> prioritas = ['Urgent', 'High', 'Medium', 'Low'];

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
    final judul = ['Dashboard', 'Daftar Tugas', 'Pengingat', 'Profil'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'TaskMate',
          style: const TextStyle(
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

  // DASHBOARD
  Widget dashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Halo, ${AuthService.namaPengguna ?? 'Mahasiswa'}! 👋',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                Icon(Icons.assignment_turned_in, color: Colors.white, size: 40),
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

  // KARTU RINGKASAN
  Widget kartuRingkasan(String judul, int jumlah, IconData ikon, Color warna) {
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
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(judul, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  // HALAMAN DAFTAR TUGAS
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

  // KARTU TUGAS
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
              const PopupMenuItem(value: 'Edit', child: Text('Edit Tugas')),
              const PopupMenuItem(value: 'Hapus', child: Text('Hapus Tugas')),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'Belum Dikerjakan',
                child: Text('Belum Dikerjakan'),
              ),
              const PopupMenuItem(
                value: 'Dalam Proses',
                child: Text('Dalam Proses'),
              ),
              const PopupMenuItem(value: 'Selesai', child: Text('Selesai')),
            ],
          ),
        ],
      ),
    );
  }

  // FORM TAMBAH DAN EDIT
  Future<void> bukaForm({DataTugas? tugas}) async {
    final hasil = await showDialog<DataTugas>(
      context: context,
      builder: (context) => FormTugasDialog(tugas: tugas),
    );

    if (hasil != null) {
      setState(() {
        if (tugas == null) {
          daftarTugas.add(hasil);
        } else {
          int index = daftarTugas.indexWhere((t) => t.id == tugas.id);
          if (index != -1) {
            daftarTugas[index] = hasil;
          }
        }
      });
    }
  }

  // HAPUS TUGAS
  void hapusTugas(DataTugas tugas) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: Text('Apakah kamu yakin ingin menghapus ${tugas.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                daftarTugas.remove(tugas);
              });
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // HALAMAN PENGINGAT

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

        // PENGINGAT H-3
        pengingatCard(
          '3 Hari Sebelum Deadline',
          'Pengingat H-3',
          Icons.calendar_today,
          pengingatH3,
          (value) => setState(() => pengingatH3 = value),
        ),

        // PENGINGAT H-1
        pengingatCard(
          '1 Hari Sebelum Deadline',
          'Pengingat H-1',
          Icons.event,
          pengingatH1,
          (value) => setState(() => pengingatH1 = value),
        ),

        // PENGINGAT 2 JAM
        pengingatCard(
          '2 Jam Sebelum Deadline',
          'Pengingat 2 Jam',
          Icons.alarm,
          pengingat2Jam,
          (value) => setState(() => pengingat2Jam = value),
        ),

        const SizedBox(height: 25),

        // PENGINGAT CUSTOM
        const Text(
          'Pengingat Custom',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        Card(
          color: Colors.white,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.edit_calendar, color: Color(0xFF146C66)),
                    SizedBox(width: 10),
                    Text(
                      'Atur Waktu Sendiri',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                const Text(
                  'Pilih jam pengingat sesuai keinginanmu.',
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Aktifkan pengingat custom'),

                    Switch(
                      value: pengingatCustomAktif,
                      activeThumbColor: const Color(0xFF146C66),
                      onChanged: (value) {
                        setState(() {
                          pengingatCustomAktif = value;
                        });
                      },
                    ),
                  ],
                ),

                const Divider(),

                const Text(
                  'Waktu Pengingat',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final pilih = await showTimePicker(
                        context: context,
                        initialTime: waktuCustom,
                      );

                      if (pilih != null) {
                        setState(() {
                          waktuCustom = pilih;
                        });
                      }
                    },
                    icon: const Icon(Icons.access_time),
                    label: Text('Pilih Jam: ${waktuCustom.format(context)}'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF146C66),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  pengingatCustomAktif
                      ? 'Pengingat custom aktif pada pukul ${waktuCustom.format(context)}'
                      : 'Pengingat custom belum diaktifkan.',
                  style: TextStyle(
                    fontSize: 12,
                    color: pengingatCustomAktif ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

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
        secondary: Icon(ikon, color: const Color(0xFF146C66)),
        title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subjudul),
        value: aktif,
        activeThumbColor: const Color(0xFF146C66),
        onChanged: onChanged,
      ),
    );
  }

  // HALAMAN PROFIL
  Widget halamanProfil() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),

        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFFB9E2DC),
          child: Icon(Icons.person, size: 55, color: Color(0xFF146C66)),
        ),

        const SizedBox(height: 15),

        Center(
          child: Text(
            AuthService.namaPengguna ?? 'Mahasiswa',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),

        Center(
          child: Text(
            AuthService.emailPengguna ?? '-',
            style: const TextStyle(color: Colors.grey),
          ),
        ),

        const SizedBox(height: 35),

        const ListTile(
          leading: Icon(Icons.person_outline),
          title: Text('Nama Pengguna'),
          subtitle: Text('Mahasiswa'),
        ),

        const Divider(),

        const ListTile(
          leading: Icon(Icons.email_outlined),
          title: Text('Email'),
          subtitle: Text('mahasiswa@email.com'),
        ),

        const Divider(),

        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Tentang TaskMate'),
          subtitle: Text('Aplikasi Penjadwalan Tugas Mahasiswa'),
        ),

        const SizedBox(height: 30),

        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () {
              AuthService().logout();

              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          ),
        ),
      ],
    );
  }
}

// FORM TUGAS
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

    namaController = TextEditingController(text: widget.tugas?.nama ?? '');

    matkulController = TextEditingController(text: widget.tugas?.matkul ?? '');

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
      title: Text(widget.tugas == null ? 'Tambah Tugas' : 'Edit Tugas'),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(labelText: 'Nama Tugas'),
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
                decoration: const InputDecoration(labelText: 'Mata Kuliah'),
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
                decoration: const InputDecoration(labelText: 'Kategori'),
                items:
                    [
                      'Individu',
                      'Kelompok',
                      'Praktikum',
                      'Kuis',
                      'Proyek Akhir',
                      'Tugas Rutin',
                    ].map((item) {
                      return DropdownMenuItem(value: item, child: Text(item));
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
                decoration: const InputDecoration(labelText: 'Prioritas'),
                items: ['Urgent', 'High', 'Medium', 'Low'].map((item) {
                  return DropdownMenuItem(value: item, child: Text(item));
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

                  if (pilih != null) {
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
            if (!formKey.currentState!.validate()) {
              return;
            }

            final hasil = DataTugas(
              id:
                  widget.tugas?.id ??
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
