/// ============================================================
/// App Date Format Utilities
/// SellTrack V5
/// ============================================================

class AppDateFormat {
  AppDateFormat._();

  /// Convert DateTime -> ISO8601 String
  static String toIso(DateTime dateTime) {
    return dateTime.toIso8601String();
  }

  /// Convert ISO8601 String -> DateTime
  static DateTime fromIso(String value) {
    return DateTime.parse(value);
  }

  /// Current DateTime
  static DateTime now() {
    return DateTime.now();
  }

  /// Current ISO8601 String
  static String nowIso() {
    return DateTime.now().toIso8601String();
  }

  /// Beginning of today
  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}