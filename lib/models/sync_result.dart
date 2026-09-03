/// ------------------------------------------------------------
/// SellTrack
/// File: sync_result.dart
/// Module: Model
/// Purpose: Sync Result Model
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

class SyncResult {
  final bool success;
  final int uploaded;
  final int failed;
  final String message;

  const SyncResult({
    required this.success,
    required this.uploaded,
    required this.failed,
    required this.message,
  });
}