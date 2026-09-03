import 'package:flutter/material.dart';

import '../../services/kpi_service.dart';
import 'dashboard_card.dart';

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

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Today's Sales",
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          Text(
            todaySales.toStringAsFixed(0),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const Divider(height: 32),

          _buildRow(
            context,
            "MTD Sales",
            "${mtdSales.toStringAsFixed(0)} / ${monthlyTarget.toStringAsFixed(0)}",
          ),

          const SizedBox(height: 12),

          _buildRow(
            context,
            "Achievement",
            "${kpi.achievement.toStringAsFixed(1)}%",
          ),

          const SizedBox(height: 12),

          _buildRow(
            context,
            "Expected Progress",
            "${kpi.expectedProgress.toStringAsFixed(1)}%",
          ),

          const SizedBox(height: 12),

          _buildRow(
            context,
            "Variance",
            "${kpi.variance >= 0 ? '+' : ''}${kpi.variance.toStringAsFixed(1)}%",
          ),

          const Divider(height: 32),

          Row(
            children: [
              const Text("Status"),
              const Spacer(),
              Text(
                _statusText(),
                style: TextStyle(
                  color: _statusColor(),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    String title,
    String value,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(title),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }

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
        return "Ahead Plan";
    }
  }
}