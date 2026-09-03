/// ------------------------------------------------------------
/// SellTrack V5
/// File: inventory_service.dart
/// Module: Inventory Service
/// Purpose: Inventory Business Logic
/// ------------------------------------------------------------

import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/inventory_model.dart';

class InventoryService {
  InventoryService._();

  static final InventoryService instance = InventoryService._();

  // ============================================================
  // Save Inventory
  // ============================================================

  Future<int> saveInventory(InventoryModel inventoryTransaction) async {
    final db = await DatabaseHelper.instance.database;

    return await db.insert(
      DBTables.inventoryTransaction,
      inventoryTransaction.toMap(), // Đã sửa tên biến cho đúng
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ============================================================
  // Get All Inventory
  // ============================================================

  Future<List<InventoryModel>> getAllInventory() async {
    final db = await DatabaseHelper.instance.database; // Đã thêm .database

    final result = await db.query(
      DBTables.inventoryTransaction,
      orderBy: 'created_at DESC',
    );

    return result.map(InventoryModel.fromMap).toList();
  }

  // ============================================================
  // Get Inventory By Store
  // ============================================================

  Future<List<InventoryModel>> getByStore(String storeCode) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      DBTables.inventoryTransaction,
      where: 'store_code = ?',
      whereArgs: [storeCode],
      orderBy: 'created_at DESC',
    );

    return result.map(InventoryModel.fromMap).toList();
  }

  // ============================================================
  // Get Inventory By User
  // ============================================================

  Future<List<InventoryModel>> getByUser(String userCode) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      DBTables.inventoryTransaction,
      where: 'user_code = ?',
      whereArgs: [userCode],
      orderBy: 'created_at DESC',
    );

    return result.map(InventoryModel.fromMap).toList();
  }

  // ============================================================
  // Get Pending Sync
  // ============================================================

  Future<List<InventoryModel>> getPendingSync() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      DBTables.inventoryTransaction,
      where: 'sync_status = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );

    return result.map(InventoryModel.fromMap).toList();
  }

  // ============================================================
  // Update Sync Status
  // ============================================================

  Future<int> updateSyncStatus(
    int id,
    int syncStatus,
  ) async {
    final db = await DatabaseHelper.instance.database;

    return await db.update(
      DBTables.inventoryTransaction,
      {
        'sync_status': syncStatus,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // Delete Inventory
  // ============================================================

  Future<int> deleteInventory(int id) async {
    final db = await DatabaseHelper.instance.database;

    return await db.delete(
      DBTables.inventoryTransaction,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // Clear Inventory
  // ============================================================

  Future<int> clearInventory() async {
    final db = await DatabaseHelper.instance.database;

    return await db.delete(DBTables.inventoryTransaction);
  }

  // ============================================================
  // Inventory Count
  // ============================================================

  Future<int> getInventoryCount() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DBTables.inventoryTransaction}',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }
}