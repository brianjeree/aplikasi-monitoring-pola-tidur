import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/sleep_data.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;

  static Database? _database;

  DBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sleep_data.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sleep_data (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sleepTime TEXT,
            wakeTime TEXT,
            duration TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertSleepData(SleepData data) async {
    final db = await database;
    return await db.insert('sleep_data', data.toMap());
  }

  Future<List<SleepData>> getAllSleepData() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('sleep_data');
    return result.map((map) => SleepData.fromMap(map)).toList();
  }
}
