/// ------------------------------------------------------------
/// SellTrack
/// File: pg_summary_model.dart
/// Module: Model
/// Purpose: PG Dashboard Summary Model
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

@immutable
class PgSummaryModel {
  final String pgCode;

  /// Total sales amount
  final double sales;

  /// Number of categories sold
  final int categoryFocus;

  /// Monthly achievement percentage
  final double actualPercent;

  /// Difference between Actual and Time Gone
  final double variancePercent;

  const PgSummaryModel({
    required this.pgCode,
    required this.sales,
    required this.categoryFocus,
    required this.actualPercent,
    required this.variancePercent,
  });

  PgSummaryModel copyWith({
    String? pgCode,
    double? sales,
    int? categoryFocus,
    double? actualPercent,
    double? variancePercent,
  }) {
    return PgSummaryModel(
      pgCode: pgCode ?? this.pgCode,
      sales: sales ?? this.sales,
      categoryFocus: categoryFocus ?? this.categoryFocus,
      actualPercent: actualPercent ?? this.actualPercent,
      variancePercent: variancePercent ?? this.variancePercent,
    );
  }

  factory PgSummaryModel.empty() {
    return const PgSummaryModel(
      pgCode: '',
      sales: 0,
      categoryFocus: 0,
      actualPercent: 0,
      variancePercent: 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pg_code': pgCode,
      'sales': sales,
      'category_focus': categoryFocus,
      'actual_percent': actualPercent,
      'variance_percent': variancePercent,
    };
  }

  factory PgSummaryModel.fromMap(Map<String, dynamic> map) {
    return PgSummaryModel(
      pgCode: map['pg_code'] ?? '',
      sales: (map['sales'] as num?)?.toDouble() ?? 0,
      categoryFocus:
          (map['category_focus'] as num?)?.toInt() ?? 0,
      actualPercent:
          (map['actual_percent'] as num?)?.toDouble() ?? 0,
      variancePercent:
          (map['variance_percent'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  String toString() {
    return 'PgSummaryModel('
        'pgCode: $pgCode, '
        'sales: $sales, '
        'categoryFocus: $categoryFocus, '
        'actualPercent: $actualPercent, '
        'variancePercent: $variancePercent'
        ')';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PgSummaryModel &&
            pgCode == other.pgCode &&
            sales == other.sales &&
            categoryFocus == other.categoryFocus &&
            actualPercent == other.actualPercent &&
            variancePercent == other.variancePercent;
  }

  @override
  int get hashCode => Object.hash(
        pgCode,
        sales,
        categoryFocus,
        actualPercent,
        variancePercent,
      );
}