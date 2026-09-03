/// ------------------------------------------------------------
/// SellTrack
/// File: report_summary_card.dart
/// Module: Report
/// Purpose: Daily Report Summary Card
/// ------------------------------------------------------------

import 'package:flutter/material.dart';

class ReportSummaryCard extends StatelessWidget {
  final int totalSku;
  final double openingInventoryValue;
  final String sales;
  final double monthlyTarget;
  final double targetAchievementPercent;
  final double brandFocusSales;
  final String lastSync;
  final bool isCollapsed;

  const ReportSummaryCard({
    super.key,
    required this.totalSku,
    required this.openingInventoryValue,
    required this.sales,
    required this.monthlyTarget,
    required this.targetAchievementPercent,
    required this.brandFocusSales,
    required this.lastSync,
    this.isCollapsed = false,
  });

  // ============================================================
  // Format Money
  //
  // Example:
  // 4345000 -> 4,345,000 đ
  // ============================================================

  String _formatMoney(String value) {
    final number = double.tryParse(
          value
              .replaceAll(',', '')
              .replaceAll('đ', '')
              .trim(),
        ) ??
        0;

    return _formatDoubleMoney(number);
  }

  String _formatDoubleMoney(double value) {
    final formatted = value
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
        );

    return '$formatted đ';
  }

  // ============================================================
  // Format Achievement %
  // ============================================================

  String _formatAchievementPercent() {
    return '${targetAchievementPercent.toStringAsFixed(1)}%';
  }

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    // ==========================================================
    // COLLAPSED
    // ==========================================================

    if (isCollapsed) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceAround,
          children: [
            _buildCollapsedItem(
              'Sales',
              _formatMoney(sales),
              Colors.green,
            ),

            _buildCollapsedItem(
              'Tồn đầu kỳ',
              _formatDoubleMoney(
                openingInventoryValue,
              ),
              Colors.deepOrange,
            ),

            _buildCollapsedItem(
              'Brand Focus',
              _formatDoubleMoney(
                brandFocusSales,
              ),
              Colors.purple,
            ),

            // ==================================================
            // TARGET ACHIEVEMENT
            // ==================================================

            _buildCollapsedItem(
              'Target',
              _formatAchievementPercent(),
              Colors.blue,
            ),
          ],
        ),
      );
    }

    // ============================================================
    // EXPANDED
    // ============================================================

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          "Today's Summary",
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 12),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.65,
          children: [
            // ==================================================
            // SALES
            // ==================================================

            _buildSummaryCard(
              title: 'Sales',
              value: _formatMoney(sales),
              icon: Icons.shopping_cart,
              iconColor: Colors.green,
              bgColor:
                  const Color(0xFFE8F5E9),
            ),

            // ==================================================
            // OPENING INVENTORY
            // ==================================================

            _buildSummaryCard(
              title: 'Tồn đầu kỳ',
              value: _formatDoubleMoney(
                openingInventoryValue,
              ),
              icon: Icons.inventory_2,
              iconColor: Colors.deepOrange,
              bgColor:
                  const Color(0xFFFFF3E0),
            ),

            // ==================================================
            // BRAND FOCUS
            // ==================================================

            _buildSummaryCard(
              title: 'Brand Focus',
              value: _formatDoubleMoney(
                brandFocusSales,
              ),
              icon: Icons.star,
              iconColor: Colors.purple,
              bgColor:
                  const Color(0xFFF3E5F5),
            ),

            // ==================================================
            // TARGET
            //
            // MTD Sales / Monthly Target
            // ==================================================

            _buildSummaryCard(
              title: 'Target',
              value:
                  _formatAchievementPercent(),
              subValue:
                  '/ ${_formatDoubleMoney(monthlyTarget)}',
              icon: Icons.track_changes,
              iconColor: Colors.blue,
              bgColor:
                  const Color(0xFFE3F2FD),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // Summary Card
  // ============================================================

  Widget _buildSummaryCard({
    required String title,
    required String value,
    String? subValue,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius:
            BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 18,
              ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: FittedBox(
                  alignment:
                      Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight:
                          FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),

              if (subValue != null) ...[
                const SizedBox(width: 4),

                Text(
                  subValue,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Collapsed Item
  // ============================================================

  Widget _buildCollapsedItem(
    String label,
    String value,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 2),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 11,
                fontWeight:
                    FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}