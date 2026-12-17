
import '../core/database/app_database.dart';
import '../models/task.dart';

class TaskRepository {
  final AppDatabase _database = AppDatabase.instance;

  // READ: Mengambil semua tugas
  Future<List<Task>> getAllTasks() async {
    final db = await _database.database;

    final result = await db.query(
      'tasks',
      orderBy: 'task_date ASC, start_time ASC',
    );

    return result.map((item) => Task.fromMap(item)).toList();
  }

  // CREATE: Menambahkan tugas
  Future<int> addTask(Task task) async {
    final db = await _database.database;

    return db.insert(
      'tasks',
      task.toMap(),
    );
  }

  // UPDATE: Mengedit tugas
  Future<int> updateTask(Task task) async {
    if (task.id == null) {
      throw ArgumentError('Task ID tidak boleh kosong.');
    }

    final db = await _database.database;

    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // DELETE: Menghapus tugas
  Future<int> deleteTask(int id) async {
    final db = await _database.database;

    return db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // UPDATE STATUS: Mengubah status tugas
  Future<int> updateStatus(int id, String status) async {
    final db = await _database.database;

    return db.update(
      'tasks',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
