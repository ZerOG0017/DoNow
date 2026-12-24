
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task.dart';

class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mengambil koleksi tugas milik pengguna yang sedang login
  CollectionReference<Map<String, dynamic>> get _tasks {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('tasks');
  }

  // READ: Mengambil semua tugas
  Future<List<Task>> getAllTasks() async {
    final result = await _tasks.get();

    final tasks = result.docs.map((doc) {
      return Task.fromMap(doc.data());
    }).toList();

    tasks.sort((a, b) {
      final dateComparison = a.taskDate.compareTo(b.taskDate);

      if (dateComparison != 0) {
        return dateComparison;
      }

      return a.startTime.compareTo(b.startTime);
    });

    return tasks;
  }

  // CREATE: Menambahkan tugas
  Future<int> addTask(Task task) async {
    final id = DateTime.now().microsecondsSinceEpoch;

    await _tasks.doc(id.toString()).set({
      ...task.toMap(),
      'id': id,
    });

    return id;
  }

  // UPDATE: Mengedit tugas
  Future<int> updateTask(Task task) async {
    if (task.id == null) {
      throw ArgumentError('Task ID tidak boleh kosong.');
    }

    await _tasks.doc(task.id.toString()).set(
      task.toMap(),
    );

    return 1;
  }

  // DELETE: Menghapus tugas
  Future<int> deleteTask(int id) async {
    await _tasks.doc(id.toString()).delete();

    return 1;
  }

  // UPDATE STATUS: Mengubah status tugas
  Future<int> updateStatus(int id, String status) async {
    await _tasks.doc(id.toString()).update({
      'status': status,
    });

    return 1;
  }
}
