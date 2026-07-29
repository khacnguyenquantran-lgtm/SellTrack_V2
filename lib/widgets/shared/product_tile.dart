import 'package:flutter/material.dart';

import '../services/kpi_service.dart';

class KPICard extends StatelessWidget {
  final double todaySales;
  final double mtdSales;
  final double monthlyTarget;
  final KPIResult kpi;

  const KPICard({
    super.key,
    required this.todaySales,
    required this.mtdSales,
    required this.monthlyTarget,
    required this.kpi,
  });

  Color _statusColor() {
    switch (kpi.status) {
      case ProgressStatus.behind:
        return Colors.red;

      case ProgressStatus.onTrack:
        return Colors.orange;

      case ProgressStatus.ahead:
        return Colors.green;
    }
  }

  String _statusText() {
    switch (kpi.status) {
      case ProgressStatus.behind:
        return "Behind Plan";

      case ProgressStatus.onTrack:
        return "On Plan";

      case ProgressStatus.ahead:
        return "Ahead of Plan";
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Today's Sales",
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              todaySales.toStringAsFixed(0),
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Divider(height: 28),

            _buildRow(
              "MTD Sales",
              "${mtdSales.toStringAsFixed(0)} / ${monthlyTarget.toStringAsFixed(0)}",
            ),

            const SizedBox(height: 12),

            _buildRow(
              "Achievement",
              "${kpi.achievement.toStringAsFixed(1)}%",
            ),

            const SizedBox(height: 12),

            _buildRow(
              "Expected Progress",
              "${kpi.expectedProgress.toStringAsFixed(1)}%",
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [

                  Text(
                    _statusText(),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "${kpi.variance >= 0 ? "+" : ""}${kpi.variance.toStringAsFixed(1)}%",
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    String title,
    String value,
  ) {
    return Row(
      children: [

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),
        ),

        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}