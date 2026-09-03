import '../utils/plan_status.dart';

class KpiData {
  final double achievement;
  final double expected;
  final double variance;
  final PlanStatus status;

  const KpiData({
    required this.achievement,
    required this.expected,
    required this.variance,
    required this.status,
  });
}