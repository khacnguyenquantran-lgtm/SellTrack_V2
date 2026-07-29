import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'tables.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();

    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, 'selltrack.db');

    print('Database Path: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    print('Creating SellTrack Database...');

    // Product Master
    await db.execute('''
      CREATE TABLE ${DBTables.product} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barcode TEXT NOT NULL,
        sku_code TEXT NOT NULL,
        sku_name TEXT NOT NULL,
        brand TEXT,
        category TEXT,
        uom TEXT,
        carton_qty INTEGER,
        unit_price REAL,
        status TEXT
      )
    ''');

    // Store Master
    await db.execute('''
      CREATE TABLE ${DBTables.store} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_code TEXT NOT NULL,
        store_name TEXT NOT NULL,
        account TEXT,
        sub_account TEXT,
        region TEXT,
        province TEXT,
        district TEXT,
        address TEXT,
        status TEXT
      )
    ''');

    // MSL Master
    await db.execute('''
      CREATE TABLE ${DBTables.msl} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_code TEXT NOT NULL,
        sku_code TEXT NOT NULL,
        msl INTEGER DEFAULT 1
      )
    ''');

    // Transaction
    await db.execute('''
      CREATE TABLE ${DBTables.transaction} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        txn_no TEXT,
        txn_date TEXT,
        txn_time TEXT,
        store_code TEXT,
        user_code TEXT,
        barcode TEXT,
        sku_code TEXT,
        qty INTEGER DEFAULT 0,
        sync_status INTEGER DEFAULT 0
      )
    ''');

    // App Config
    await db.execute('''
      CREATE TABLE ${DBTables.appConfig} (
        config_key TEXT PRIMARY KEY,
        config_value TEXT
      )
    ''');

    print('SellTrack Database Created Successfully');
  }
}