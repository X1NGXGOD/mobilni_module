import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// SQLite CRUD для задач (завдання 2).
class TaskDatabase {
  Database? _db;

  static const _dbName = 'tasks.db';
  static const _table = 'tasks';

  /// Ініціалізує БД і створює таблицю [tasks], якщо її ще немає.
  Future<void> initDb() async {
    if (_db != null) return;

    final dir = await getDatabasesPath();
    final path = p.join(dir, _dbName);

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            isDone INTEGER NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('Викличте initDb() перед використанням TaskDatabase');
    }
    return db;
  }

  /// Нова задача: isDone = 0, createdAt — поточний час ISO 8601.
  Future<int> addTask(String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Назва задачі не може бути порожньою');
    }
    return _database.insert(_table, {
      'title': trimmed,
      'isDone': 0,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  /// Усі задачі як список мап (рядки з БД).
  Future<List<Map<String, dynamic>>> getAllTasks() async {
    final rows = await _database.query(_table, orderBy: 'id ASC');
    return rows;
  }

  /// Оновлює прапорець виконання (0 / 1 у БД).
  Future<int> toggleTask(int id, bool isDone) async {
    return _database.update(
      _table,
      {'isDone': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTask(int id) async {
    return _database.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  /// Тільки невиконані (isDone = 0).
  Future<List<Map<String, dynamic>>> getActiveTasks() async {
    return _database.query(
      _table,
      where: 'isDone = ?',
      whereArgs: [0],
      orderBy: 'id ASC',
    );
  }

  /// Закриття з’єднання (наприклад, у тестах).
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
