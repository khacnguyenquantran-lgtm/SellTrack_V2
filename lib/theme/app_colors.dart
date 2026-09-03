import 'package:flutter/material.dart';

/// =======================================================
/// SellTrack Color System
/// Version : V1.1
/// =======================================================

class AppColors {
  AppColors._();

  // ===== Brand =====

  static const Color primary = Color(0xFF1565C0);
  static const Color secondary = Color(0xFF29B6F6);

  // ===== Background =====

  static const Color background = Color(0xFFF5F7FA);
  static const Color card = Colors.white;

  // ===== Text =====

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);

  // ===== KPI =====

  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFD32F2F);

  // ===== Border =====

  static const Color border = Color(0xFFE0E0E0);

  // ===== Divider =====

  static const Color divider = Color(0xFFEEEEEE);

  // =======================================================
  // Legacy aliases (backward compatibility)
  // =======================================================

  static const Color primaryLight = secondary;
  static const Color text = textPrimary;
  static const Color subText = textSecondary;
  static const Color danger = error;
}