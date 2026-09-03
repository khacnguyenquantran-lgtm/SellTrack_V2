/// ------------------------------------------------------------
/// SellTrack V5
/// File: inventory_period_model.dart
/// Module: Inventory Engine
/// Purpose: Inventory Period Entity
///
/// Database Schema Version : V6
/// Architecture            : ADR-001
///
/// Table:
///   inventory_period
/// ------------------------------------------------------------

class InventoryPeriodModel {
  final String periodId;

  final String storeCode;
  final String userCode;

  final String? periodName;

  final DateTime periodStart;
  final DateTime? periodEnd;

  /// Period status
  ///
  /// OPEN   = Đang kiểm tồn
  /// CLOSED = Đã hoàn tất
  /// CANCELLED = Hủy kỳ
  final String status;

  final DateTime createdAt;
  final DateTime? closedAt;

  /// 0 = Chưa đồng bộ
  /// 1 = Đã đồng bộ
  final int synced;

  const InventoryPeriodModel({
    required this.periodId,
    required this.storeCode,
    required this.userCode,
    this.periodName,
    required this.periodStart,
    this.periodEnd,
    required this.status,
    required this.createdAt,
    this.closedAt,
    this.synced = 0,
  });

  // ============================================================
  // From SQLite Map
  // ============================================================

  factory InventoryPeriodModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return InventoryPeriodModel(
      periodId: map['period_id'] as String? ?? '',
      storeCode: map['store_code'] as String? ?? '',
      userCode: map['user_code'] as String? ?? '',
      periodName: map['period_name'] as String?,
      periodStart: DateTime.parse(
        map['period_start'] as String,
      ),
      periodEnd: map['period_end'] != null
          ? DateTime.parse(map['period_end'] as String)
          : null,
      status: map['status'] as String? ?? 'OPEN',
      createdAt: DateTime.parse(
        map['created_at'] as String,
      ),
      closedAt: map['closed_at'] != null
          ? DateTime.parse(map['closed_at'] as String)
          : null,
      synced: (map['synced'] as num?)?.toInt() ?? 0,
    );
  }

  // ============================================================
  // To SQLite Map
  // ============================================================

  Map<String, dynamic> toMap() {
    return {
      'period_id': periodId,
      'store_code': storeCode,
      'user_code': userCode,
      'period_name': periodName,
      'period_start': periodStart.toIso8601String(),
      'period_end': periodEnd?.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
      'synced': synced,
    };
  }

  // ============================================================
  // Copy With
  // ============================================================

  InventoryPeriodModel copyWith({
    String? periodId,
    String? storeCode,
    String? userCode,
    String? periodName,
    DateTime? periodStart,
    DateTime? periodEnd,
    String? status,
    DateTime? createdAt,
    DateTime? closedAt,
    int? synced,
  }) {
    return InventoryPeriodModel(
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

  // ============================================================
  // To String
  // ============================================================

  @override
  String toString() {
    return '''
InventoryPeriodModel(
  periodId: $periodId,
  storeCode: $storeCode,
  userCode: $userCode,
  periodName: $periodName,
  periodStart: $periodStart,
  periodEnd: $periodEnd,
  status: $status,
  createdAt: $createdAt,
  closedAt: $closedAt,
  synced: $synced
)
''';
  }
}