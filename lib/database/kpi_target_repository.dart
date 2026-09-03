/// ------------------------------------------------------------
/// SellTrack
/// File: kpi_target_repository.dart
/// Module: Database
/// Purpose: KPI Target Repository with Firestore Fallback
/// Database Schema Version: 9
/// Author: OpenAI + Mr Quân
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'database_helper.dart';
import 'tables.dart';
import 'package:sqflite/sqflite.dart';

class KpiTargetRepository {
  KpiTargetRepository();

  final DatabaseHelper _databaseHelper =
      DatabaseHelper.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future get _db async =>
      _databaseHelper.database;

  // ============================================================
  // Get Target By User + Month
  // ============================================================

  Future<Map<String, dynamic>?> getTargetByUserAndMonth({
    required String userCode,
    required String monthYear,
  }) async {
    try {
      final db = await _db;
      final formattedUserCode = userCode.trim().toUpperCase();

      // 1. Check in local SQLite database
      final result = await db.query(
        DBTables.kpiTarget,
        where: '''
          user_code = ?
          AND month_year = ?
        ''',
        whereArgs: [
          formattedUserCode,
          monthYear,
        ],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return result.first;
      }

      // 2. Fallback to Cloud Firestore if local database is empty
      final docId = '${formattedUserCode}_$monthYear';
      final docSnapshot = await _firestore
          .collection('kpi_targets')
          .doc(docId)
          .get();

      if (docSnapshot.exists && docSnapshot.data() != null) {
        final data = docSnapshot.data()!;

        // Cache into local SQLite for offline access
        try {
          await db.insert(
            DBTables.kpiTarget,
            {
              'user_code': data['user_code'] ?? formattedUserCode,
              'month_year': data['month_year'] ?? monthYear,
              'target_sales': data['target_sales'] ?? 0,
              'target_brand_focus': data['target_brand_focus'] ?? 0,
              'working_days': data['working_days'] ?? 0,
              'passed_days': data['passed_days'] ?? 0,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        } catch (insertErr) {
          debugPrint('KpiTargetRepository local insert error: $insertErr');
        }

        return data;
      }

      return null;
    } catch (e) {
      debugPrint(
        'KpiTargetRepository.getTargetByUserAndMonth() Error: $e',
      );
      rethrow;
    }
  }

  // ============================================================
  // Get Current Month Target
  // ============================================================

  Future<Map<String, dynamic>?> getCurrentTarget({
    required String userCode,
  }) async {
    final now = DateTime.now();

    final monthYear =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    return getTargetByUserAndMonth(
      userCode: userCode,
      monthYear: monthYear,
    );
  }

  // ============================================================
  // Get Target Sales
  // ============================================================

  Future<double> getCurrentTargetSales({
    required String userCode,
  }) async {
    final target = await getCurrentTarget(
      userCode: userCode,
    );

    if (target == null) {
      return 0;
    }

    return (target['target_sales'] as num?)
            ?.toDouble() ??
        0;
  }

  // ============================================================
  // Get Target Brand Focus
  // ============================================================

  Future<double> getCurrentTargetBrandFocus({
    required String userCode,
  }) async {
    final target = await getCurrentTarget(
      userCode: userCode,
    );

    if (target == null) {
      return 0;
    }

    return (target['target_brand_focus'] as num?)
            ?.toDouble() ??
        0;
  }
}