/// ------------------------------------------------------------
/// SellTrack
/// File: product_repository.dart
/// Module: Database
/// Purpose: Product Master Repository
/// Database Schema Version: 8
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product_model.dart';
import 'database_helper.dart';
import 'tables.dart';

class ProductRepository {
  ProductRepository();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Database> get _db async => _databaseHelper.database;

  // ============================================================
  // Insert Product
  // ============================================================

  Future<int> insert(Map<String, dynamic> product) async {
    try {
      final db = await _db;

      return await db.insert(
        DBTables.product,
        product,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('ProductRepository.insert() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Batch Upsert
  // ============================================================

  Future<void> batchUpsert(
    List<ProductModel> products,
  ) async {
    try {
      final db = await _db;

      final batch = db.batch();

      for (final product in products) {
        batch.insert(
          DBTables.product,
          product.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(
        noResult: true,
        continueOnError: false,
      );

      debugPrint(
        'ProductRepository : Imported ${products.length} products.',
      );
    } catch (e) {
      debugPrint('ProductRepository.batchUpsert() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Find Product By Barcode
  // ============================================================

  Future<Map<String, dynamic>?> findByBarcode(
    String barcode,
  ) async {
    try {
      final db = await _db;

      final result = await db.query(
        DBTables.product,
        where: 'barcode = ?',
        whereArgs: [barcode],
        limit: 1,
      );

      if (result.isEmpty) {
        return null;
      }

      return result.first;
    } catch (e) {
      debugPrint('ProductRepository.findByBarcode() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Get All Products
  // ============================================================

  Future<List<Map<String, dynamic>>> getAll() async {
    try {
      final db = await _db;

      return await db.query(
        DBTables.product,
        orderBy: 'product_name ASC',
      );
    } catch (e) {
      debugPrint('ProductRepository.getAll() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Product Count
  // ============================================================

  Future<int> count() async {
    try {
      final db = await _db;

      final result = await db.rawQuery(
        'SELECT COUNT(*) AS total FROM ${DBTables.product}',
      );

      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      debugPrint('ProductRepository.count() Error: $e');
      rethrow;
    }
  }
// ============================================================
// Update Brand Focus By Barcode
// ============================================================

Future<int> updateFocusByBarcode({
  required String barcode,
  required int focus7,
  required int focus8,
  required int focus9,
}) async {
  try {
    final db = await _db;

    return await db.update(
      DBTables.product,
      {
        'focus_7': focus7,
        'focus_8': focus8,
        'focus_9': focus9,
      },
      where: 'barcode = ?',
      whereArgs: [barcode.trim()],
    );
  } catch (e) {
    debugPrint(
      'ProductRepository.updateFocusByBarcode() Error: $e',
    );
    rethrow;
  }
}
  // ============================================================
  // Delete All Products
  // ============================================================

  Future<int> deleteAll() async {
    try {
      final db = await _db;

      return await db.delete(DBTables.product);
    } catch (e) {
      debugPrint('ProductRepository.deleteAll() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Delete By Barcode
  // ============================================================

  Future<int> deleteByBarcode(
    String barcode,
  ) async {
    try {
      final db = await _db;

      return await db.delete(
        DBTables.product,
        where: 'barcode = ?',
        whereArgs: [barcode],
      );
    } catch (e) {
      debugPrint('ProductRepository.deleteByBarcode() Error: $e');
      rethrow;
    }
  }
}