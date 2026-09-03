enum ProgressStatus {
  behind,
  onTrack,
  ahead,
}

class KPIResult {
  final double achievement;
  final double expectedProgress;
  final double variance;
  final ProgressStatus status;

  const KPIResult({
    required this.achievement,
    required this.expectedProgress,
    required this.variance,
    required this.status,
  });
}

class KPIService {
  /// Số ngày làm việc mặc định trong tháng
  static const int defaultWorkingDays = 26;

  /// Vùng dung sai (%)
  /// ±2% được xem là đang đi đúng kế hoạch
  static const double tolerance = 2.0;

  /// Tính KPI cho Daily Report / Dashboard
  static KPIResult calculate({
    required double mtdSales,
    required double monthlyTarget,
    required int workingDay,
    int totalWorkingDays = defaultWorkingDays,
  }) {
    // Tránh chia cho 0
    if (monthlyTarget <= 0) {
      return const KPIResult(
        achievement: 0,
        expectedProgress: 0,
        variance: 0,
        status: ProgressStatus.onTrack,
      );
    }

    // Giới hạn số ngày làm việc
    final safeWorkingDay = workingDay.clamp(0, totalWorkingDays);

    // Achievement (%)
    final achievement = (mtdSales / monthlyTarget) * 100;

    // Time Gone / Expected Progress (%)
    final expectedProgress =
        (safeWorkingDay / totalWorkingDays) * 100;

    // Chênh lệch giữa thực tế và kế hoạch
    final variance = achievement - expectedProgress;

    ProgressStatus status;

    if (variance < -tolerance) {
      status = ProgressStatus.behind;
    } else if (variance > tolerance) {
      status = ProgressStatus.ahead;
    } else {
      status = ProgressStatus.onTrack;
    }

    return KPIResult(
      achievement: achievement,
      expectedProgress: expectedProgress,
      variance: variance,
      status: status,
    );
  }
}