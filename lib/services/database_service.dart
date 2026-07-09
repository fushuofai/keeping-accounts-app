import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/work_record.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final appDir = await getApplicationDocumentsDirectory();
    // 创建"记账App数据"子文件夹
    final dataDir = p.join(appDir.path, '记账App数据');
    await Directory(dataDir).create(recursive: true);
    final dbPath = p.join(dataDir, 'work_records.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE work_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            amount REAL,
            unit_price REAL,
            quantity REAL,
            final_amount REAL NOT NULL,
            note TEXT DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_date ON work_records(date)',
        );
      },
    );
  }

  /// 插入一条记录
  Future<int> insertRecord(WorkRecord record) async {
    final db = await database;
    return await db.insert('work_records', record.toMap());
  }

  /// 更新一条记录
  Future<int> updateRecord(WorkRecord record) async {
    final db = await database;
    return await db.update(
      'work_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  /// 删除一条记录
  Future<int> deleteRecord(int id) async {
    final db = await database;
    return await db.delete('work_records', where: 'id = ?', whereArgs: [id]);
  }

  /// 查询某个月的所有记录
  Future<List<WorkRecord>> getRecordsByMonth(int year, int month) async {
    final db = await database;
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';
    final maps = await db.query(
      'work_records',
      where: "date LIKE ?",
      whereArgs: ['$monthStr%'],
      orderBy: 'date DESC, created_at DESC',
    );
    return maps.map((m) => WorkRecord.fromMap(m)).toList();
  }

  /// 获取某个月的每日汇总（柱状图数据）
  Future<Map<String, double>> getDailySummary(int year, int month) async {
    final db = await database;
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';
    final result = await db.rawQuery('''
      SELECT date, SUM(final_amount) as total
      FROM work_records
      WHERE date LIKE ?
      GROUP BY date
      ORDER BY date ASC
    ''', ['$monthStr%']);

    final map = <String, double>{};
    for (final row in result) {
      map[row['date'] as String] = (row['total'] as num).toDouble();
    }
    return map;
  }

  /// 获取某年的总额
  Future<double> getYearTotal(int year) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(final_amount), 0) as total
      FROM work_records
      WHERE date LIKE ?
    ''', ['$year-%']);
    return (result.first['total'] as num).toDouble();
  }

  /// 获取某个月的总额
  Future<double> getMonthTotal(int year, int month) async {
    final db = await database;
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(final_amount), 0) as total
      FROM work_records
      WHERE date LIKE ?
    ''', ['$monthStr%']);
    return (result.first['total'] as num).toDouble();
  }

  /// 获取所有记录（按日期倒序）
  Future<List<WorkRecord>> getAllRecords() async {
    final db = await database;
    final maps = await db.query(
      'work_records',
      orderBy: 'date DESC, created_at DESC',
    );
    return maps.map((m) => WorkRecord.fromMap(m)).toList();
  }
}
