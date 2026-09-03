/// ------------------------------------------------------------
/// SellTrack
/// File: auth_session_service.dart
/// Module: Authentication
/// Purpose: Persist PG login session + persistent device ID locally
/// ------------------------------------------------------------

import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/tables.dart';

class AuthSessionService {
  AuthSessionService._();

  static final AuthSessionService instance = AuthSessionService._();

  static const String _loggedInKey = 'auth_logged_in';
  static const String _userCodeKey = 'auth_user_code';
  static const String _roleKey = 'auth_role';
  static const String _storeCodeKey = 'auth_store_code';
  static const String _storeNameKey = 'auth_store_name';

  // Persistent ID of THIS physical installation/device.
  static const String _deviceIdKey = 'auth_device_id';

  // ==========================================================
  // DEVICE ID
  // ==========================================================

  Future<String> getDeviceId() async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.query(
      DBTables.appConfig,
      where: 'config_key = ?',
      whereArgs: [_deviceIdKey],
      limit: 1,
    );

    if (rows.isNotEmpty) {
      final existing =
          rows.first['config_value']?.toString().trim() ?? '';

      if (existing.isNotEmpty) {
        return existing;
      }
    }

    final deviceId = _generateDeviceId();

    await db.insert(
      DBTables.appConfig,
      {
        'config_key': _deviceIdKey,
        'config_value': deviceId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return deviceId;
  }

  String _generateDeviceId() {
    final random = Random.secure();

    final timestamp =
        DateTime.now().microsecondsSinceEpoch.toRadixString(16);

    final randomPart = List.generate(
      24,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();

    return 'ST-$timestamp-$randomPart';
  }

  // ==========================================================
  // SAVE PG SESSION
  // ==========================================================

  Future<void> savePgSession({
    required String userCode,
    required String role,
    required String storeCode,
    required String storeName,
  }) async {
    final db = await DatabaseHelper.instance.database;

    Future<void> save(String key, String value) async {
      await db.insert(
        DBTables.appConfig,
        {
          'config_key': key,
          'config_value': value,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await save(_loggedInKey, '1');
    await save(
      _userCodeKey,
      userCode.trim().toUpperCase(),
    );
    await save(
      _roleKey,
      role.trim().toUpperCase(),
    );
    await save(
      _storeCodeKey,
      storeCode.trim(),
    );
    await save(
      _storeNameKey,
      storeName.trim(),
    );
  }

  // ==========================================================
  // GET PG SESSION
  // ==========================================================

  Future<Map<String, String>?> getPgSession() async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.query(
      DBTables.appConfig,
      where: 'config_key IN (?, ?, ?, ?, ?)',
      whereArgs: [
        _loggedInKey,
        _userCodeKey,
        _roleKey,
        _storeCodeKey,
        _storeNameKey,
      ],
    );

    final values = <String, String>{};

    for (final row in rows) {
      final key = row['config_key']?.toString();
      final value = row['config_value']?.toString();

      if (key != null && value != null) {
        values[key] = value;
      }
    }

    if (values[_loggedInKey] != '1') {
      return null;
    }

    final userCode =
        values[_userCodeKey]?.trim() ?? '';

    final role =
        values[_roleKey]?.trim().toUpperCase() ?? '';

    final storeCode =
        values[_storeCodeKey]?.trim() ?? '';

    final storeName =
        values[_storeNameKey]?.trim() ?? '';

    if (userCode.isEmpty ||
        role != 'PG' ||
        storeCode.isEmpty ||
        storeName.isEmpty) {
      return null;
    }

    return {
      'userCode': userCode,
      'role': role,
      'storeCode': storeCode,
      'storeName': storeName,
    };
  }

  // ==========================================================
  // CLEAR LOCAL SESSION
  //
  // IMPORTANT:
  // Device ID is NOT deleted.
  // It belongs to the physical installation.
  // ==========================================================

  Future<void> clearSession() async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      DBTables.appConfig,
      where: 'config_key IN (?, ?, ?, ?, ?)',
      whereArgs: [
        _loggedInKey,
        _userCodeKey,
        _roleKey,
        _storeCodeKey,
        _storeNameKey,
      ],
    );
  }
}