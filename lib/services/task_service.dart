
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login');
    }

    return user.uid;
  }

  // Koleksi tugas pengguna
  CollectionReference<Map<String, dynamic>> get _tasks {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('tasks');
  }

  // Koleksi pengingat pengguna
  CollectionReference<Map<String, dynamic>> get _reminders {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('reminders');
  }

  // ================= TUGAS =================

  Future<void> simpanTugas(
    String id,
    Map<String, dynamic> data,
  ) async {
    await _tasks.doc(id).set(data);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> ambilTugas() {
    return _tasks.snapshots();
  }

  Future<void> hapusTugas(String id) async {
    await _tasks.doc(id).delete();
  }

  // ================= PENGINGAT =================

  Future<void> simpanPengingat(
    String id,
    Map<String, dynamic> data,
  ) async {
    await _reminders.doc(id).set(data);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> ambilPengingat() {
    return _reminders.snapshots();
  }

  Future<void> hapusPengingat(String id) async {
    await _reminders.doc(id).delete();
  }
}
