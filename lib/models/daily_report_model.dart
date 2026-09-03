/// ------------------------------------------------------------
/// SellTrack
/// File: daily_report_model.dart
/// Module: Model
/// Purpose: Daily Report Model
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'product_summary_model.dart';

class DailyReportModel {
  /// Store
  final String storeCode;
  final String storeName;

  /// Report
  final DateTime reportDate;

  /// Summary
  final int totalQty;
  final int totalCategory;
  final double totalSales;

  /// SKU Coverage
  final int skuCoverage;
  final int totalSku;

  /// Sync
  final bool isSubmitted;
  final String syncStatus;
  final DateTime? syncTime;

  /// Product List
  final List<ProductSummaryModel> products;

  const DailyReportModel({
    required this.storeCode,
    required this.storeName,
    required this.reportDate,
    required this.totalQty,
    required this.totalCategory,
    required this.totalSales,
    required this.skuCoverage,
    required this.totalSku,
    required this.isSubmitted,
    required this.syncStatus,
    required this.products,
    this.syncTime,
  });

  /// ------------------------------------------------------------
  /// Coverage %
  /// ------------------------------------------------------------

  double get coveragePercent {
    if (totalSku == 0) return 0;
    return (skuCoverage / totalSku) * 100;
  }

  /// ------------------------------------------------------------
  /// Copy With
  /// ------------------------------------------------------------

  DailyReportModel copyWith({
    String? storeCode,
    String? storeName,
    DateTime? reportDate,
    int? totalQty,
    int? totalCategory,
    double? totalSales,
    int? skuCoverage,
    int? totalSku,
    bool? isSubmitted,
    String? syncStatus,
    DateTime? syncTime,
    List<ProductSummaryModel>? products,
  }) {
    return DailyReportModel(
      storeCode: storeCode ?? this.storeCode,
      storeName: storeName ?? this.storeName,
      reportDate: reportDate ?? this.reportDate,
      totalQty: totalQty ?? this.totalQty,
      totalCategory: totalCategory ?? this.totalCategory,
      totalSales: totalSales ?? this.totalSales,
      skuCoverage: skuCoverage ?? this.skuCoverage,
      totalSku: totalSku ?? this.totalSku,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      syncStatus: syncStatus ?? this.syncStatus,
      syncTime: syncTime ?? this.syncTime,
      products: products ?? this.products,
    );
  }

  @override
  String toString() {
    return 'DailyReportModel('
        'storeCode: $storeCode, '
        'storeName: $storeName, '
        'totalQty: $totalQty, '
        'totalCategory: $totalCategory, '
        'totalSales: $totalSales, '
        'skuCoverage: $skuCoverage/$totalSku'
        ')';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyReportModel &&
          other.storeCode == storeCode &&
          other.reportDate == reportDate;

  @override
  int get hashCode => Object.hash(storeCode, reportDate);
}