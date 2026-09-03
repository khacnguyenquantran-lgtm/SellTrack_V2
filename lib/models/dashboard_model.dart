/// ------------------------------------------------------------
/// SellTrack V5 - Dashboard Models
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';
import 'store_health_model.dart';

@immutable
class DashboardModel {
  final double salesOverall;
  final double focusSales;
  final double targetOverall;
  final double achievement;
  final double timeProgress;
  final double focusTarget;
  final double focusAchievement;
  final double gap;
  final int pendingUpload;
  final String executionStatus;
  final List<PgPerformance> pgPerformance;
  final List<StorePerformance> storePerformance;
  final List<StoreHealthData> storeHealth;

  const DashboardModel({
    this.salesOverall = 0,
    this.targetOverall = 0,
    this.achievement = 0,
    this.timeProgress = 0,
    this.focusSales = 0,
    this.focusTarget = 0,
    this.focusAchievement = 0,
    this.gap = 0,
    this.pendingUpload = 0,
    this.executionStatus = '',
    this.pgPerformance = const [],
    this.storePerformance = const [],
    this.storeHealth = const [],
  });

  factory DashboardModel.empty() => const DashboardModel();

  DashboardModel copyWith({
    double? salesOverall,
    double? targetOverall,
    double? achievement,
    double? timeProgress,
    double? focusSales,
    double? focusTarget,
    double? focusAchievement,
    double? gap,
    int? pendingUpload,
    String? executionStatus,
    List<PgPerformance>? pgPerformance,
    List<StorePerformance>? storePerformance,
    List<StoreHealthData>? storeHealth,
  }) => DashboardModel(
        salesOverall: salesOverall ?? this.salesOverall,
        targetOverall: targetOverall ?? this.targetOverall,
        achievement: achievement ?? this.achievement,
        timeProgress: timeProgress ?? this.timeProgress,
        focusSales: focusSales ?? this.focusSales,
        focusTarget: focusTarget ?? this.focusTarget,
        focusAchievement: focusAchievement ?? this.focusAchievement,
        gap: gap ?? this.gap,
        pendingUpload: pendingUpload ?? this.pendingUpload,
        executionStatus: executionStatus ?? this.executionStatus,
        pgPerformance: pgPerformance ?? this.pgPerformance,
        storePerformance: storePerformance ?? this.storePerformance,
        storeHealth: storeHealth ?? this.storeHealth,
      );
}

@immutable
class PgMonthlyPerformance {
  final String label;
  final double achievement;

  const PgMonthlyPerformance({
    required this.label,
    required this.achievement,
  });
}

@immutable
class PgPerformance {
  final String pgCode;
  final String fullName;
  final String avatarUrl;
  final String avatarData;

  // Existing Dashboard fields.
  final double sales;
  final int qty;
  final int sku;
  final int totalSku;

  // PG Detail - Sales.
  final double mtdSales;
  final double target;
  final double actual;
  final double gap;
  final double achievement;

  // PG Detail - Brand Focus.
  final double brandFocusSales;
  final double brandFocusTarget;
  final double brandFocusAchievement;

  // PG Detail - Execution.
  final int unsold45Days;
  final int oosSku;

  // PG Detail - Progress and quarter chart.
  final String status;
  final List<PgMonthlyPerformance> history;

  // Existing reserved fields.
  final double gap100;
  final double gap110;

  const PgPerformance({
    required this.pgCode,
    this.fullName = '',
    this.avatarUrl = '',
    this.avatarData = '',
    this.sales = 0,
    this.qty = 0,
    this.sku = 0,
    this.totalSku = 0,
    this.mtdSales = 0,
    this.target = 0,
    this.actual = 0,
    this.gap = 0,
    this.achievement = 0,
    this.brandFocusSales = 0,
    this.brandFocusTarget = 0,
    this.brandFocusAchievement = 0,
    this.unsold45Days = 0,
    this.oosSku = 0,
    this.status = '',
    this.history = const [],
    this.gap100 = 0,
    this.gap110 = 0,
  });
}

@immutable
class StorePerformance {
  final String storeCode;
  final double target;
  final double actual;
  final double gap;
  final double achievement;
  final double gap100;
  final double gap110;
  final String status;

  const StorePerformance({
    required this.storeCode,
    required this.target,
    required this.actual,
    required this.gap,
    required this.achievement,
    required this.gap100,
    required this.gap110,
    required this.status,
  });
}
