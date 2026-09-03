/// ------------------------------------------------------------
/// SellTrack
/// File: user_service.dart
/// Module: Service
/// Purpose: User Login Service with Firebase & SQLite Local Cache
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import '../database/tables.dart';

class UserService {
  UserService._();

  static final UserService instance = UserService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get users =>
      _firestore.collection('users');

  // ==========================================================
  // Login (Online với Firestore, Offline với SQLite Cache)
  // ==========================================================

  Future<UserModel?> login({
    required String userCode,
    required String password,
    Database? localDb,
  }) async {
    final String formattedCode = userCode.trim().toUpperCase();

    try {
      // 1. Đăng nhập Online qua Firestore
      final doc = await users.doc(formattedCode).get();

      if (!doc.exists) {
        return null;
      }

      final user = UserModel.fromMap(doc.data()!);

      if (!user.active || user.password != password) {
        return null;
      }

      // 2. Cache thông tin User vào SQLite Local khi đăng nhập thành công
      if (localDb != null) {
        await cacheUserToLocal(localDb, user);
      }

      return user;
    } catch (e) {
      // 3. Fallback: Nếu không có mạng hoặc lỗi kết nối, đăng nhập Offline từ SQLite
      if (localDb != null) {
        return await _loginOffline(localDb, formattedCode, password);
      }
      return null;
    }
  }

  // ==========================================================
  // Get User
  // ==========================================================

  Future<UserModel?> getUser(String userCode) async {
    final doc = await users.doc(userCode.toUpperCase()).get();

    if (!doc.exists) {
      return null;
    }

    return UserModel.fromMap(doc.data()!);
  }

  // ==========================================================
  // Create / Update User (Firestore + SQLite Sync)
  // ==========================================================

  Future<void> saveUser(UserModel user, {Database? localDb}) async {
    final formattedCode = user.userCode.toUpperCase();
    
    // Save to Cloud
    await users.doc(formattedCode).set(user.toMap());

    // Sync to SQLite Local
    if (localDb != null) {
      await cacheUserToLocal(localDb, user);
    }
  }

  // ==========================================================
  // HELPER METHODS
  // ==========================================================

  /// Lưu/Cập nhật thông tin User vào SQLite Local
  Future<void> cacheUserToLocal(Database db, UserModel user) async {
    await db.insert(
      DBTables.userProfile,
      {
        'user_code': user.userCode,
        'full_name': user.fullName,
        'role': user.role,
        'store_code': user.storeCode ?? '',
        'is_active': user.active ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Đăng nhập Offline từ SQLite khi mất kết nối mạng
  Future<UserModel?> _loginOffline(
      Database db, String userCode, String password) async {
    final List<Map<String, dynamic>> maps = await db.query(
      DBTables.userProfile,
      where: 'user_code = ? AND is_active = 1',
      whereArgs: [userCode],
    );

    if (maps.isNotEmpty) {
      final userMap = Map<String, dynamic>.from(maps.first);
      // Gán password truyền vào để tái tạo UserModel hợp lệ từ Cache
      userMap['password'] = password; 
      
      final user = UserModel.fromMap(userMap);
      return user;
    }
    return null;
  }
}