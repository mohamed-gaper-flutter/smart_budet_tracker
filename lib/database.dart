// ignore_for_file: avoid_print

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('budget_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // جدول المتغيرات الأساسية للميزانية
    await db.execute('''
      CREATE TABLE budget_table (
        id INTEGER PRIMARY KEY,
        totalBudget REAL,
        spend REAL,
        remaining REAL
      )
    ''');

    // جدول سجل المعاملات والمعاملات المضافة
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        amount REAL,
        data TEXT,
        time TEXT,
        isIncome INTEGER
      )
    ''');
  }

  // --- دوال حفظ واسترجاع الميزانية والمتغيرات ---

  Future<void> saveBudgetData(double totalBudget, double spend, double remaining) async {
    final db = await instance.database;
    await db.insert(
      'budget_table',
      {
        'id': 1,
        'totalBudget': totalBudget,
        'spend': spend,
        'remaining': remaining,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveBudgetVariables(double totalBudget, double spend, double remaining) async {
    await saveBudgetData(totalBudget, spend, remaining);
  }

  Future<Map<String, double>> loadBudgetVariables() async {
    try {
      final db = await instance.database;
      final result = await db.query('budget_table');

      if (result.isNotEmpty) {
        final row = result.first;
        return {
          'totalBudget': double.tryParse(row['totalBudget']?.toString() ?? '0') ?? 0.0,
          'spend': double.tryParse(row['spend']?.toString() ?? '0') ?? 0.0,
          'remaining': double.tryParse(row['remaining']?.toString() ?? '0') ?? 0.0,
        };
      }
    } catch (e) {
      print("Error loading budget variables: $e");
    }

    return {'totalBudget': 0.0, 'spend': 0.0, 'remaining': 0.0};
  }

  // --- دوال التعامل مع المعاملات (Transactions) ---

  Future<int> insertTransaction(Map<String, dynamic> row) async {
    final db = await instance.database;
    Map<String, dynamic> dbRow = Map.from(row);
    if (dbRow.containsKey('isIncome') && dbRow['isIncome'] is bool) {
      dbRow['isIncome'] = (dbRow['isIncome'] as bool) ? 1 : 0;
    }
    return await db.insert('transactions', dbRow);
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    try {
      final db = await instance.database;
      final result = await db.query('transactions', orderBy: 'id DESC');

      return result.map((item) {
        Map<String, dynamic> mutableItem = Map.from(item);
        if (mutableItem.containsKey('isIncome')) {
          mutableItem['isIncome'] = mutableItem['isIncome'] == 1;
        }
        return mutableItem;
      }).toList();
    } catch (e) {
      print("Error loading transactions: $e");
      return [];
    }
  }
  Future<int> deleteAllTransactions() async {
  final db = await instance.database;
  return await db.delete('transactions');
}

  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}