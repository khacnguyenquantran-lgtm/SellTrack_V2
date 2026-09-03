/// ------------------------------------------------------------
/// SellTrack
/// File: user_model.dart
/// Module: Model
/// Purpose: User Model
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

@immutable
class UserModel {
  final String userCode;
  final String password;
  final String fullName;
  final String role;
  final bool active;
  final String? storeCode;

  const UserModel({
    required this.userCode,
    required this.password,
    required this.fullName,
    required this.role,
    required this.active,
    this.storeCode,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userCode: map['user_code'] ?? '',
      password: map['password'] ?? '',
      fullName: map['full_name'] ?? '',
      role: map['role'] ?? 'PG',
      active: map['active'] is bool
          ? map['active']
          : (map['active'] == 1 || map['is_active'] == 1),
      storeCode: map['store_code'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_code': userCode,
      'password': password,
      'full_name': fullName,
      'role': role,
      'active': active,
      'store_code': storeCode,
    };
  }

  UserModel copyWith({
    String? userCode,
    String? password,
    String? fullName,
    String? role,
    bool? active,
    String? storeCode,
  }) {
    return UserModel(
      userCode: userCode ?? this.userCode,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      active: active ?? this.active,
      storeCode: storeCode ?? this.storeCode,
    );
  }
}