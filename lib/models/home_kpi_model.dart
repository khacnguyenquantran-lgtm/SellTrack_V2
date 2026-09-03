/// ------------------------------------------------------------
/// SellTrack
/// File: home_kpi_model.dart
/// Module: Home KPI
/// Purpose: Home KPI calculation result
/// ------------------------------------------------------------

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
  });
}