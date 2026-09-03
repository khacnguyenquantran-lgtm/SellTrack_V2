import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class ProductDatabase {
  ProductDatabase._();

  static final ProductDatabase instance = ProductDatabase._();

  static const String tableName = 'products';

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, 'selltrack.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE $tableName (
  barcode TEXT PRIMARY KEY,
  skuCode TEXT NOT NULL,
  name TEXT NOT NULL,
  brand TEXT NOT NULL,
  category TEXT NOT NULL,
  uom TEXT NOT NULL,
  price REAL NOT NULL,
  active INTEGER NOT NULL
)
''');
      },
    );
  }
}