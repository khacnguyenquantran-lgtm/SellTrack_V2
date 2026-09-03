/// ------------------------------------------------------------
/// SellTrack
/// File: transaction_repository.dart
/// Module: Repository
/// Purpose: Sales Transaction Repository
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  TransactionRepository();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<Database> get _db async => _databaseHelper.database;

  // ============================================================
  // Insert Transaction
  // ============================================================

  Future<int> insert(TransactionModel transaction) async {
    try {
      final db = await _db;

      return await db.insert(
        DBTables.salesTransaction,
        transaction.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('TransactionRepository.insert() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Get All Transactions
  // ============================================================

  Future<List<Map<String, dynamic>>> getAll() async {
    try {
      final db = await _db;

      return await db.query(
        DBTables.salesTransaction,
        orderBy: 'txn_datetime DESC',
      );
    } catch (e) {
      debugPrint('TransactionRepository.getAll() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Get Unsynced Transactions
  // ============================================================

  Future<List<TransactionModel>> getUnsynced() async {
    try {
      final db = await _db;

      final result = await db.query(
        DBTables.salesTransaction,
        where: 'sync_status = ?',
        whereArgs: [0],
        orderBy: 'txn_datetime ASC',
      );

      return result
          .map((e) => TransactionModel.fromMap(e))
          .toList();
    } catch (e) {
      debugPrint('TransactionRepository.getUnsynced() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Mark Transaction Synced
  // ============================================================

  Future<int> markSynced(int id) async {
    try {
      final db = await _db;

      return await db.update(
        DBTables.salesTransaction,
        {
          'sync_status': 1,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      debugPrint('TransactionRepository.markSynced() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Delete All Transactions
  // ============================================================

  Future<int> deleteAll() async {
    try {
      final db = await _db;

      return await db.delete(
        DBTables.salesTransaction,
      );
    } catch (e) {
      debugPrint('TransactionRepository.deleteAll() Error: $e');
      rethrow;
    }
  }

  // ============================================================
  // Daily Report Queries
  // ============================================================

  Future<List<TransactionModel>> getByDate({
    required String storeCode,
    required DateTime reportDate,
  }) async {
    throw UnimplementedError();
  }

  Future<List<TransactionModel>> getByMonth({
    required String storeCode,
    required DateTime reportDate,
  }) async {
    throw UnimplementedError();
  }
}