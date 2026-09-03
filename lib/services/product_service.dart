/// ------------------------------------------------------------
/// SellTrack
/// File: product_service.dart
/// Module: Service
/// Purpose: Product Master Business Logic
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/product.dart';

class ProductService {
  // Thêm Singleton pattern để đồng bộ với InventoryService
  ProductService._();
  static final ProductService instance = ProductService._();

  // ============================================================
  // Find Product By Barcode
  // ============================================================

  Future<Product?> findByBarcode(String barcode) async {
    final db = await DatabaseHelper.instance.database;

    final cleanBarcode = barcode.trim();

    debugPrint('');
    debugPrint('========================================');
    debugPrint('PRODUCT SEARCH');
    debugPrint('========================================');
    debugPrint('Barcode : [$cleanBarcode]');

    final total = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DBTables.product}',
          ),
        ) ??
        0;

    debugPrint('Database Count : $total');

    // Debug 10 sản phẩm đầu tiên
    final sample = await db.query(
      DBTables.product,
      columns: ['barcode', 'product_name'],
      limit: 10,
    );

    debugPrint('========== FIRST 10 PRODUCTS ==========');

    for (final row in sample) {
      debugPrint(row.toString());
    }

    debugPrint('=======================================');

    final result = await db.query(
      DBTables.product,
      where: 'barcode = ?',
      whereArgs: [cleanBarcode],
      limit: 1,
    );

    debugPrint('Query Result : ${result.length}');

    if (result.isEmpty) {
      debugPrint('❌ PRODUCT NOT FOUND');
      debugPrint('========================================');
      return null;
    }

    debugPrint('✅ PRODUCT FOUND');
    debugPrint(result.first.toString());
    debugPrint('========================================');

    return Product.fromMap(result.first);
  }

  // ============================================================
  // Get All Products
  // ============================================================

  Future<List<Product>> getAll() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      DBTables.product,
      orderBy: 'product_name ASC',
    );

    return result.map(Product.fromMap).toList();
  }

  // ============================================================
  // Product Count
  // ============================================================

  Future<int> getProductCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DBTables.product}',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ============================================================
  // Debug Database
  // ============================================================

  Future<void> debugDatabase() async {
    final db = await DatabaseHelper.instance.database;

    final total = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DBTables.product}',
          ),
        ) ??
        0;

    debugPrint('');
    debugPrint('========================================');
    debugPrint('DATABASE DEBUG');
    debugPrint('========================================');
    debugPrint('Total Product : $total');

    final rows = await db.query(
      DBTables.product,
      limit: 20,
    );

    for (final row in rows) {
      debugPrint(row.toString());
    }

    debugPrint('========================================');
  }
}