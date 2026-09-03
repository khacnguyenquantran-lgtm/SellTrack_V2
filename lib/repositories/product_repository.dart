/// ------------------------------------------------------------
/// SellTrack
/// File: product_repository.dart
/// Module: Repository
/// Purpose: Product Master Repository
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/product_database.dart';
import '../models/product.dart';

class ProductRepository {
  ProductRepository();

  Future<Database> get _db async => ProductDatabase.instance.database;

  // ============================================================
  // Mapping
  // ============================================================

  Map<String, dynamic> _toMap(Product product) {
    return {
      'barcode': product.barcode,
      'skuCode': product.skuCode,
      'name': product.name,
      'brand': product.brand,
      'category': product.category,
      'uom': product.uom,
      'price': product.price,
      'active': product.active ? 1 : 0,
    };
  }

  Product _fromMap(Map<String, dynamic> map) {
    return Product(
      barcode: map['barcode'] as String,
      skuCode: map['skuCode'] as String,
      name: map['name'] as String,
      brand: map['brand'] as String,
      category: map['category'] as String,
      uom: map['uom'] as String,
      price: (map['price'] as num).toDouble(),
      active: (map['active'] as int) == 1,
    );
  }

  // ============================================================
  // Get All Products
  // ============================================================

  Future<List<Product>> getAll() async {
    try {
      final db = await _db;

      final result = await db.query(
        ProductDatabase.tableName,
        orderBy: 'name ASC',
      );

      return result.map(_fromMap).toList();
    } catch (e) {
      debugPrint('ProductRepository.getAll() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Get Active Products
  // ============================================================

  Future<List<Product>> getActiveProducts() async {
    throw UnimplementedError();
  }

  // ============================================================
  // Get Product By Barcode
  // ============================================================

  Future<Product?> getByBarcode(String barcode) async {
    throw UnimplementedError();
  }

  // ============================================================
  // Get Product By SKU Code
  // ============================================================

  Future<Product?> getBySku(String skuCode) async {
    throw UnimplementedError();
  }

  // ============================================================
  // Insert Product
  // ============================================================

  Future<void> insert(Product product) async {
    try {
      final db = await _db;

      await db.insert(
        ProductDatabase.tableName,
        _toMap(product),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('ProductRepository.insert() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Delete All Products
  // ============================================================

  Future<void> deleteAll() async {
    try {
      final db = await _db;

      await db.delete(ProductDatabase.tableName);
    } catch (e) {
      debugPrint('ProductRepository.deleteAll() Error: $e');
      rethrow;
    }
  }
}