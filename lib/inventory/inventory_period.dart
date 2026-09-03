import 'inventory_status.dart';
import '../constants/date_format.dart';

/// ============================================================
/// Inventory Period Model
/// SellTrack V5
/// ============================================================
///
/// Represents one inventory counting period for a single store.
///
/// SQLite Table:
/// inventory_period
///
/// Firestore Collection:
/// inventory_period
///
class InventoryPeriod {
  final String periodId;
  final String storeCode;
  final String userCode;
  final String? periodName;

  final DateTime periodStart;
  final DateTime? periodEnd;

  final String status;

  final DateTime createdAt;
  final DateTime? closedAt;

  final bool synced;

  const InventoryPeriod({
    required this.periodId,
    required this.storeCode,
    required this.userCode,
    this.periodName,
    required this.periodStart,
    this.periodEnd,
    required this.status,
    required this.createdAt,
    this.closedAt,
    this.synced = false,
  });

  // ==========================================================
  // Copy With
  // ==========================================================

  InventoryPeriod copyWith({
    String? periodId,
    String? storeCode,
    String? userCode,
    String? periodName,
    DateTime? periodStart,
    DateTime? periodEnd,
    String? status,
    DateTime? createdAt,
    DateTime? closedAt,
    bool? synced,
  }) {
    return InventoryPeriod(
      periodId: periodId ?? this.periodId,
      storeCode: storeCode ?? this.storeCode,
      userCode: userCode ?? this.userCode,
      periodName: periodName ?? this.periodName,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      closedAt: closedAt ?? this.closedAt,
      synced: synced ?? this.synced,
    );
  }

  // ==========================================================
  // SQLite
  // ==========================================================

  factory InventoryPeriod.fromMap(Map<String, dynamic> map) {
    return InventoryPeriod(
      periodId: map['period_id'] as String,
      storeCode: map['store_code'] as String,
      userCode: map['user_code'] as String,
      periodName: map['period_name'] as String?,
      periodStart:
          AppDateFormat.fromIso(map['period_start'] as String),
      periodEnd: map['period_end'] != null
          ? AppDateFormat.fromIso(
              map['period_end'] as String,
            )
          : null,
      status: map['status'] as String,
      createdAt:
          AppDateFormat.fromIso(map['created_at'] as String),
      closedAt: map['closed_at'] != null
          ? AppDateFormat.fromIso(
              map['closed_at'] as String,
            )
          : null,
      synced: (map['synced'] ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'period_id': periodId,
      'store_code': storeCode,
      'user_code': userCode,
      'period_name': periodName,
      'period_start': AppDateFormat.toIso(periodStart),
      'period_end': periodEnd != null
          ? AppDateFormat.toIso(periodEnd!)
          : null,
      'status': status,
      'created_at': AppDateFormat.toIso(createdAt),
      'closed_at': closedAt != null
          ? AppDateFormat.toIso(closedAt!)
          : null,
      'synced': synced ? 1 : 0,
    };
  }

  // ==========================================================
  // JSON (Firebase / API)
  // ==========================================================

  factory InventoryPeriod.fromJson(
      Map<String, dynamic> json) {
    return InventoryPeriod.fromMap(json);
  }

  Map<String, dynamic> toJson() => toMap();

  // ==========================================================
  // Computed Properties
  // ==========================================================

  bool get isOpen => status == InventoryStatus.open;

  bool get isClosed => status == InventoryStatus.closed;

  bool get isActive => isOpen;

  bool get isSynced => synced;

  bool get canStartInventory => isOpen;

  bool get canClose => isOpen;

  Duration? get periodDuration {
    if (closedAt == null) return null;

    return closedAt!.difference(createdAt);
  }

  bool contains(DateTime date) {
    if (date.isBefore(periodStart)) {
      return false;
    }

    if (periodEnd == null) {
      return true;
    }

    return !date.isAfter(periodEnd!);
  }

  // ==========================================================
  // Debug
  // ==========================================================

  @override
  String toString() {
    return '''
InventoryPeriod(
  periodId     : $periodId
  storeCode    : $storeCode
  userCode     : $userCode
  periodName   : $periodName
  periodStart  : $periodStart
  status       : $status
  synced       : $synced
)
''';
  }

  // ==========================================================
  // Equality
  // ==========================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is InventoryPeriod &&
        other.periodId == periodId;
  }

  @override
  int get hashCode => periodId.hashCode;
}