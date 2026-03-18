import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/wash_record_model.dart';

class WashHistoryLocalDatasource {
  static const String _tableName = 'wash_records';
  Database? _database;

  Future<void> init() async {
    _database = await _initDatabase();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'washly.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            notes TEXT,
            weather_condition TEXT,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<WashRecordModel>> getAllRecords() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'date DESC');
    return maps.map((m) => WashRecordModel.fromMap(m)).toList();
  }

  Future<WashRecordModel> insertRecord(WashRecordModel record) async {
    final db = await database;
    final id = await db.insert(_tableName, record.toMap());
    return WashRecordModel.fromMap({...record.toMap(), 'id': id});
  }

  Future<void> deleteRecord(int id) async {
    final db = await database;
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<WashRecordModel?> getLastRecord() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'date DESC', limit: 1);
    if (maps.isEmpty) return null;
    return WashRecordModel.fromMap(maps.first);
  }

  Future<List<WashRecordModel>> getRecordsByMonth(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    // Day 0 of the next month equals the last day of the current month.
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59).toIso8601String();
    final maps = await db.query(
      _tableName,
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date DESC',
    );
    return maps.map((m) => WashRecordModel.fromMap(m)).toList();
  }
}
