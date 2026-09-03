/// ------------------------------------------------------------
/// SellTrack V5
/// File: pg_detail_screen.dart
/// Module: CDS Dashboard / PG Detail
/// Purpose: Compact one-screen PG execution detail.
/// ------------------------------------------------------------

import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/dashboard_model.dart';

/// One historical achievement point for the PG performance chart.
///
/// The dashboard can pass the current quarter (3 months). We do not invent
/// historical values when the CDS service has not supplied them yet.
class PgMonthlyPoint {
  final String label;
  final double achievement;

  const PgMonthlyPoint({
    required this.label,
    required this.achievement,
  });
}

class PgDetailScreen extends StatelessWidget {
  final PgPerformance pg;

  /// MTD sales.
  final double? salesMtd;

  /// Monthly sales target.
  final double? salesTarget;

  /// MTD Brand Focus sales.
  final double? brandFocusSales;

  /// Monthly Brand Focus target.
  final double? brandFocusTarget;

  /// Assortment SKUs with no sales in the monitoring period.
  final int? unsold45Days;

  /// Current OOS / low-stock SKU count.
  final int? oosSku;

  /// Progress status: TỐT / TRUNG BÌNH / CHẬM.
  final String? progressStatus;

  /// Current-quarter historical achievement points.
  ///
  /// Final UI uses up to the latest 3 points, representing the current
  /// quarter. If the service sends no history, the chart shows an empty
  /// state instead of fabricated numbers.
  final List<PgMonthlyPoint> history;

  const PgDetailScreen({
    super.key,
    required this.pg,
    this.salesMtd,
    this.salesTarget,
    this.brandFocusSales,
    this.brandFocusTarget,
    this.unsold45Days,
    this.oosSku,
    this.progressStatus,
    this.history = const [],
  });

  static const Color _pageBg = Color(0xffF4F6FA);
  static const Color _themeBlue = Color(0xff1565C0);

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat('#,###');

    final double? actualMtd =
        salesMtd ?? _nullablePositive(pg.actual);

    final double? targetMtd =
        salesTarget ?? _nullablePositive(pg.target);

    final double? achievement = _achievement(
      actual: actualMtd,
      target: targetMtd,
      fallback: _nullablePositive(pg.achievement),
    );

    final double? gap = actualMtd != null && targetMtd != null
        ? actualMtd - targetMtd
        : _nullable(pg.gap);

    final double? focusSales =
        brandFocusSales ?? _nullablePositive(pg.focusSalesCompat);

    final double? focusTarget =
        brandFocusTarget ?? _nullablePositive(pg.focusTargetCompat);

    final double? focusAchievement = _achievement(
      actual: focusSales,
      target: focusTarget,
      fallback: null,
    );

    final String status = _normalizeStatus(
      progressStatus ?? pg.status,
      achievement: achievement,
    );

    final _StatusData statusData = _statusStyle(status);

    // Final business/UI decision: chart represents the current quarter only.
    final List<PgMonthlyPoint> quarterPoints = history.length <= 3
        ? history
        : history.sublist(history.length - 3);

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        centerTitle: true,
        toolbarHeight: 54,
        title: const Text(
          'PG Detail',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                children: [
                  _PgHeader(pg: pg),

                  const SizedBox(height: 8),

                  // ------------------------------------------------------
                  // 4 KPI CARDS
                  // ------------------------------------------------------
                  Row(
                    children: [
                      Expanded(
                        child: _KpiCard(
                          title: 'MTD',
                          value: actualMtd == null
                              ? '—'
                              : '${money.format(actualMtd)} đ',
                          subtitle: targetMtd == null
                              ? 'Target —'
                              : 'Target ${money.format(targetMtd)}',
                          icon: Icons.shopping_cart_rounded,
                          backgroundColor:
                              const Color(0xffF1FAF3),
                          iconColor: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _KpiCard(
                          title: '% THỰC ĐẠT',
                          value: achievement == null
                              ? '—'
                              : '${achievement.toStringAsFixed(1)}%',
                          subtitle: 'MTD / Target',
                          icon: Icons.percent_rounded,
                          backgroundColor:
                              const Color(0xffF2F7FF),
                          iconColor: _themeBlue,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _KpiCard(
                          title: 'GAP',
                          value: gap == null
                              ? '—'
                              : '${gap >= 0 ? '+' : ''}${money.format(gap)} đ',
                          subtitle: gap == null
                              ? 'Chưa có Target'
                              : gap >= 0
                                  ? 'Vượt Target'
                                  : 'Còn thiếu',
                          icon: gap != null && gap >= 0
                              ? Icons.trending_up_rounded
                              : Icons.trending_down_rounded,
                          backgroundColor: gap != null && gap >= 0
                              ? const Color(0xffF1FAF3)
                              : const Color(0xfffff5f5),
                          iconColor: gap != null && gap >= 0
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _KpiCard(
                          title: 'BRAND FOCUS',
                          value: focusSales == null
                              ? '—'
                              : '${money.format(focusSales)} đ',
                          subtitle: focusTarget == null
                              ? 'Target —'
                              : '${money.format(focusTarget)} đ'
                                  '  •  ${focusAchievement == null ? '—' : '${focusAchievement.toStringAsFixed(1)}%'}',
                          icon: Icons.star_rounded,
                          backgroundColor:
                              const Color(0xfffffaf2),
                          iconColor: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // ------------------------------------------------------
                  // EXECUTION
                  // ------------------------------------------------------
                  _SectionTitle(
                    title: 'EXECUTION',
                    trailing: null,
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Expanded(
                        child: _ExecutionRow(
                          title: 'Danh mục chưa phát sinh',
                          value: unsold45Days == null
                              ? '—'
                              : '$unsold45Days SKU / 45 ngày',
                          icon: Icons.category_outlined,
                          color: Colors.green.shade600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ExecutionRow(
                          title: 'OOS',
                          value: oosSku == null
                              ? '—'
                              : '$oosSku SKU',
                          icon: Icons.warning_amber_rounded,
                          color: oosSku != null && oosSku! > 0
                              ? Colors.orange.shade700
                              : Colors.green.shade600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  // ------------------------------------------------------
                  // QUARTER PERFORMANCE
                  // ------------------------------------------------------
                  Row(
                    children: [
                      const Expanded(
                        child: _SectionTitle(
                          title: 'PERFORMANCE QUÝ',
                        ),
                      ),
                      Text(
                        '3 tháng hiện tại',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Expanded(
                    child: _PerformanceChart(
                      points: quarterPoints,
                      themeColor: _themeBlue,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // ------------------------------------------------------
                  // PROGRESS
                  // ------------------------------------------------------
                  _ProgressCard(
                    status: status,
                    color: statusData.color,
                    icon: statusData.icon,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static double? _nullablePositive(double value) {
    return value > 0 ? value : null;
  }

  static double? _nullable(double value) {
    return value == 0 ? null : value;
  }

  static double? _achievement({
    required double? actual,
    required double? target,
    required double? fallback,
  }) {
    if (actual != null && target != null && target > 0) {
      return (actual / target) * 100;
    }
    return fallback;
  }

  String _normalizeStatus(
    String value, {
    double? achievement,
  }) {
    final normalized = value.trim().toUpperCase();

    if (normalized.contains('TỐT') || normalized == 'GOOD') {
      return 'TỐT';
    }

    if (normalized.contains('TRUNG') ||
        normalized == 'AVERAGE') {
      return 'TRUNG BÌNH';
    }

    if (normalized.contains('CHẬM') ||
        normalized == 'SLOW') {
      return 'CHẬM';
    }

    if (achievement != null) {
      if (achievement >= 100) return 'TỐT';
      if (achievement >= 80) return 'TRUNG BÌNH';
      return 'CHẬM';
    }

    return 'ĐANG CẬP NHẬT';
  }

  _StatusData _statusStyle(String status) {
    switch (status) {
      case 'TỐT':
        return _StatusData(
          color: Colors.green.shade700,
          icon: Icons.check_circle_rounded,
        );
      case 'TRUNG BÌNH':
        return _StatusData(
          color: Colors.orange.shade700,
          icon: Icons.remove_circle_rounded,
        );
      case 'CHẬM':
        return _StatusData(
          color: Colors.red.shade700,
          icon: Icons.warning_rounded,
        );
      default:
        return _StatusData(
          color: Colors.blueGrey.shade500,
          icon: Icons.info_outline_rounded,
        );
    }
  }
}

// ================================================================
// PG HEADER
// ================================================================

class _PgHeader extends StatelessWidget {
  final PgPerformance pg;

  const _PgHeader({
    required this.pg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .025),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          _PgAvatar(
            radius: 25,
            avatarUrl: _readString(pg, 'avatarUrl'),
            avatarData: _readString(pg, 'avatarData'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pg.fullName.isEmpty ? pg.pgCode : pg.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  pg.pgCode,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _readString(Object object, String field) {
    try {
      final value = switch (field) {
        'avatarUrl' => (object as dynamic).avatarUrl,
        'avatarData' => (object as dynamic).avatarData,
        _ => '',
      };
      return value?.toString() ?? '';
    } catch (_) {
      return '';
    }
  }
}

// ================================================================
// SECTION TITLE
// ================================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;

  const _SectionTitle({
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade800,
            fontWeight: FontWeight.bold,
            letterSpacing: .6,
            fontSize: 12,
          ),
        ),
        if (trailing != null) ...[
          const Spacer(),
          Text(
            trailing!,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }
}

// ================================================================
// KPI CARD
// ================================================================

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 17,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: iconColor,
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 8.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// EXECUTION ROW
// ================================================================

class _ExecutionRow extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _ExecutionRow({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 10.5,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// PERFORMANCE CHART
// ================================================================

class _PerformanceChart extends StatelessWidget {
  final List<PgMonthlyPoint> points;
  final Color themeColor;

  const _PerformanceChart({
    required this.points,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 145,
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .025),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: points.length < 2
          ? const _EmptyChart()
          : CustomPaint(
              painter: _PerformanceChartPainter(
                points: points,
                lineColor: themeColor,
              ),
              child: const SizedBox.expand(),
            ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart_rounded,
            color: Colors.grey.shade300,
            size: 25,
          ),
          const SizedBox(width: 7),
          Text(
            'Chưa có dữ liệu lịch sử',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformanceChartPainter extends CustomPainter {
  final List<PgMonthlyPoint> points;
  final Color lineColor;

  _PerformanceChartPainter({
    required this.points,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double left = 30;
    const double right = 10;
    const double top = 20;
    const double bottom = 27;

    final double chartWidth =
        size.width - left - right;
    final double chartHeight =
        size.height - top - bottom;

    final Paint gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    const double maxValue = 120;
    const double minValue = 0;

    for (final value in [0, 50, 100]) {
      final double y = top +
          chartHeight -
          ((value - minValue) /
                  (maxValue - minValue)) *
              chartHeight;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: '$value%',
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 8,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          0,
          y - textPainter.height / 2,
        ),
      );
    }

    final List<Offset> positions = [];

    for (int i = 0; i < points.length; i++) {
      final double x = points.length == 1
          ? left + chartWidth / 2
          : left +
              chartWidth *
                  i /
                  (points.length - 1);

      final double safeAchievement =
          points[i].achievement.clamp(
            minValue,
            maxValue,
          );

      final double y = top +
          chartHeight -
          ((safeAchievement - minValue) /
                  (maxValue - minValue)) *
              chartHeight;

      positions.add(Offset(x, y));
    }

    final Path path = Path();

    for (int i = 0; i < positions.length; i++) {
      if (i == 0) {
        path.moveTo(
          positions[i].dx,
          positions[i].dy,
        );
      } else {
        path.lineTo(
          positions[i].dx,
          positions[i].dy,
        );
      }
    }

    canvas.drawPath(path, linePaint);

    // 100% target reference.
    final double targetY =
        top +
            chartHeight -
            (100 / maxValue) * chartHeight;

    final Paint targetPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1.1;

    canvas.drawLine(
      Offset(left, targetY),
      Offset(size.width - right, targetY),
      targetPaint,
    );

    for (int i = 0; i < positions.length; i++) {
      final Offset p = positions[i];
      final double value = points[i].achievement;

      final Paint outerPaint = Paint()
        ..color = lineColor
        ..style = PaintingStyle.fill;

      final Paint innerPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      // Circle with percentage inside, per final UI.
      canvas.drawCircle(p, 14, outerPaint);
      canvas.drawCircle(p, 11.5, innerPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: '${value.toStringAsFixed(0)}%',
          style: TextStyle(
            color: lineColor,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          p.dx - textPainter.width / 2,
          p.dy - textPainter.height / 2,
        ),
      );

      final labelPainter = TextPainter(
        text: TextSpan(
          text: points[i].label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 9,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();

      labelPainter.paint(
        canvas,
        Offset(
          p.dx - labelPainter.width / 2,
          size.height -
              labelPainter.height -
              2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _PerformanceChartPainter oldDelegate,
  ) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor;
  }
}

// ================================================================
// PROGRESS
// ================================================================

class _ProgressCard extends StatelessWidget {
  final String status;
  final Color color;
  final IconData icon;

  const _ProgressCard({
    required this.status,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: color.withValues(alpha: .16),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Tiến độ',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// AVATAR
// ================================================================

class _PgAvatar extends StatelessWidget {
  final double radius;
  final String avatarUrl;
  final String avatarData;

  const _PgAvatar({
    required this.radius,
    required this.avatarUrl,
    required this.avatarData,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;

    if (avatarData.trim().isNotEmpty) {
      try {
        image = MemoryImage(
          base64Decode(avatarData.trim()),
        );
      } catch (_) {
        image = null;
      }
    }

    if (image == null && avatarUrl.trim().isNotEmpty) {
      image = NetworkImage(
        avatarUrl.trim(),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.blue.shade100,
      backgroundImage: image,
      child: image == null
          ? Icon(
              Icons.person,
              color: Colors.blue.shade700,
              size: radius,
            )
          : null,
    );
  }
}

// ================================================================
// STATUS DATA
// ================================================================

class _StatusData {
  final Color color;
  final IconData icon;

  const _StatusData({
    required this.color,
    required this.icon,
  });
}

// ================================================================
// COMPATIBILITY HELPERS
// ================================================================

extension _PgCompatibility on PgPerformance {
  double get focusSalesCompat {
    try {
      final value = (this as dynamic).focusSales;
      return value is num ? value.toDouble() : 0;
    } catch (_) {
      return 0;
    }
  }

  double get focusTargetCompat {
    try {
      final value = (this as dynamic).focusTarget;
      return value is num ? value.toDouble() : 0;
    } catch (_) {
      return 0;
    }
  }
}
