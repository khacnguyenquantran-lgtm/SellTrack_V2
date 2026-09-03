/// ------------------------------------------------------------
/// SellTrack
/// File: home_kpi_model.dart
/// Module: Home KPI
/// Purpose: Home KPI calculation result
/// ------------------------------------------------------------

class UnsoldSkuModel {
  final String barcode;
  final String skuCode;
  final String productName;
  final int openingQty;

  const UnsoldSkuModel({
    required this.barcode,
    this.skuCode = '',
    this.productName = '',
    this.openingQty = 0,
  });
}

class HomeKpiModel {
  final String monthYear;

  // Sales Target
  final double targetSales;
  final double mtdSales;
  final double todaySales;

  // Brand Focus Target
  final double targetBrandFocus;
  final double mtdBrandFocus;
  final double todayBrandFocus;

  // Working Days
  final int workingDays;
  final int workedDays;
  final int remainingWorkingDays;

  // Today's Required Amount
  final double todayRequiredSales;
  final double todayRequiredBrandFocus;

  final int totalOpeningSku;
  final int soldSku;
  final int unsoldSku;
  final List<UnsoldSkuModel> unsoldSkus;

  const HomeKpiModel({
    required this.monthYear,
    required this.targetSales,
    required this.mtdSales,
    required this.todaySales,
    required this.targetBrandFocus,
    required this.mtdBrandFocus,
    required this.todayBrandFocus,
    required this.workingDays,
    required this.workedDays,
    required this.remainingWorkingDays,
    required this.todayRequiredSales,
    required this.todayRequiredBrandFocus,
    this.totalOpeningSku = 0,
    this.soldSku = 0,
    this.unsoldSku = 0,
    this.unsoldSkus = const [],
  });
}