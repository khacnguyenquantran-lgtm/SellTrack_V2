/// ------------------------------------------------------------
/// SellTrack
/// File: report_data.dart
/// Module: Report
/// Purpose: Daily Report Data Model
/// ------------------------------------------------------------

import 'report_product.dart';

class ReportData {
  // ============================================================
  // Store
  // ============================================================

  final String storeName;

  // ============================================================
  // Sales
  // ============================================================

  final int totalSku;
  final int totalQty;

  /// Today's sales value.
  final double todaySales;

  /// Month-to-date sales.
  final double mtdSales;

  /// Monthly target.
  final double monthlyTarget;

  /// Target achievement percentage.
  /// MTD Sales / Monthly Target × 100
  double get targetAchievementPercent {
    if (monthlyTarget <= 0) {
      return 0;
    }

    return (mtdSales / monthlyTarget) * 100;
  }

  /// Brand Focus sales.
  final double brandFocusSales;

  // ============================================================
  // Inventory
  // ============================================================

  final int inventorySku;
  final int inventoryQty;

  /// Opening Inventory Value.
  final double openingInventoryValue;

  // ============================================================
  // Sync
  // ============================================================

  final DateTime lastSync;

  // ============================================================
  // Products
  // ============================================================

  final List <ReportProduct>products;

  // ============================================================
  // Constructor
  // ============================================================

  const ReportData({
    this.storeName = 'Cửa hàng của tôi',

    // Sales
    required this.totalSku,
    required this.totalQty,
    required this.todaySales,
    required this.mtdSales,
    required this.monthlyTarget,
    this.brandFocusSales = 0,

    // Inventory
    this.inventorySku = 0,
    this.inventoryQty = 0,
    this.openingInventoryValue = 0,

    // Sync
    required this.lastSync,

    // Products
    required this.products,
  });

  // ============================================================
  // Empty Report
  // ============================================================

  factory ReportData.empty() {
    return ReportData(
      storeName: 'Cửa hàng của tôi',

      // Sales
      totalSku: 0,
      totalQty: 0,
      todaySales: 0,
      mtdSales: 0,
      monthlyTarget: 0,
      brandFocusSales: 0,

      // Inventory
      inventorySku: 0,
      inventoryQty: 0,
      openingInventoryValue: 0,

      // Sync
      lastSync: DateTime.now(),

      // Products
      products: const [],
    );
  }
}