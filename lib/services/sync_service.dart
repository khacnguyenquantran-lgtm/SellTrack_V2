/// ------------------------------------------------------------
/// SellTrack
/// File: sync_service.dart
/// Module: Service
/// Purpose: Upload SQLite Transactions to Firebase
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import '../models/sync_result.dart';
import '../repositories/transaction_repository.dart';
import 'firebase_service.dart';

class SyncService {
  SyncService();

  final TransactionRepository _repository = TransactionRepository();
  final FirebaseService _firebaseService = FirebaseService();

  // ============================================================
  // Upload Pending Transactions
  // ============================================================

  Future<SyncResult> uploadPendingTransactions() async {
    int uploaded = 0;
    int failed = 0;

    try {
      final transactions = await _repository.getUnsynced();

      if (transactions.isEmpty) {
        return const SyncResult(
          success: true,
          uploaded: 0,
          failed: 0,
          message: 'Không có dữ liệu cần đồng bộ.',
        );
      }

      for (final transaction in transactions) {
        try {
          await _firebaseService.uploadTransaction(transaction);

          if (transaction.id != null) {
            await _repository.markSynced(transaction.id!);
          }

          uploaded++;
        } catch (_) {
          failed++;

          return SyncResult(
            success: false,
            uploaded: uploaded,
            failed: failed,
            message: 'Mất kết nối. Vui lòng thử lại.',
          );
        }
      }

      return SyncResult(
        success: true,
        uploaded: uploaded,
        failed: 0,
        message: 'Đồng bộ thành công.',
      );
    } catch (e) {
      debugPrint('SyncService Error : $e');

      return SyncResult(
        success: false,
        uploaded: uploaded,
        failed: failed,
        message: 'Mất kết nối. Vui lòng thử lại.',
      );
    }
  }
}