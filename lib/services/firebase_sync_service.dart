/// ------------------------------------------------------------
/// SellTrack V5
/// File: firebase_sync_service.dart
/// Module: Firebase Sync
/// Purpose: Sync SQLite Transactions + Inventory -> Firestore
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import '../models/inventory_period_model.dart';
import '../models/transaction_model.dart';
import 'firestore_service.dart';
import '../inventory/inventory_repository.dart';
import 'transaction_service.dart';

class FirebaseSyncService {
  FirebaseSyncService._();

  static final FirebaseSyncService instance =
      FirebaseSyncService._();

  final FirestoreService firestore =
      FirestoreService.instance;

  final TransactionService transactionService =
      TransactionService.instance;

  final InventoryRepository inventoryRepository =
      InventoryRepository.instance;

  // ==========================================================
  // Sync Pending Transactions
  // ==========================================================

  Future<int> syncPendingTransactions() async {
    int synced = 0;

    try {
      final List<TransactionModel> pending =
          await transactionService.getPendingTransactions();

      debugPrint("====================================");
      debugPrint("☁ FIREBASE TRANSACTION SYNC START");
      debugPrint("📦 Pending Transactions : ${pending.length}");

      if (pending.isEmpty) {
        debugPrint("ℹ Không có Transaction cần đồng bộ.");
        return 0;
      }

      for (final item in pending) {
        debugPrint("------------------------------------");
        debugPrint("⬆ Uploading Transaction : ${item.txnNo}");

        await firestore.uploadTransaction(
          item.txnNo,
          item.toMap(),
        );

        debugPrint("✅ Uploaded : ${item.txnNo}");

        if (item.id != null) {
          await transactionService.markAsSynced(item.id!);

          debugPrint(
            "💾 Updated sync_status = 1 "
            "(id=${item.id})",
          );
        }

        synced++;
      }

      debugPrint("------------------------------------");
      debugPrint("🎉 Transaction Sync Finished");
      debugPrint("✔ Total Uploaded : $synced");
      debugPrint("====================================");

      return synced;
    } catch (e, s) {
      debugPrint("====================================");
      debugPrint("❌ TRANSACTION FIREBASE SYNC ERROR");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint("====================================");

      rethrow;
    }
  }

  // ==========================================================
  // Sync Pending Inventory
  // ==========================================================

  Future<int> syncPendingInventory() async {
    int synced = 0;

    try {
      final List<InventoryPeriodModel> pendingPeriods =
          await inventoryRepository.getUnsyncedPeriods();

      debugPrint("====================================");
      debugPrint("☁ FIREBASE INVENTORY SYNC START");
      debugPrint(
        "📦 Pending Inventory Periods : "
        "${pendingPeriods.length}",
      );

      if (pendingPeriods.isEmpty) {
        debugPrint("ℹ Không có Inventory cần đồng bộ.");
        return 0;
      }

      for (final period in pendingPeriods) {
        debugPrint("------------------------------------");
        debugPrint(
          "⬆ Uploading Inventory Period : "
          "${period.periodId}",
        );

        // ------------------------------------------------------
        // 1. Upload Inventory Period
        // ------------------------------------------------------

        await firestore.uploadInventoryPeriod(
          period.periodId,
          period.toMap(),
        );

        debugPrint(
          "✅ Period Uploaded : ${period.periodId}",
        );

        // ------------------------------------------------------
        // 2. Load all Inventory Details
        // ------------------------------------------------------

        final details =
            await inventoryRepository.getDetailsByPeriod(
          period.periodId,
        );

        debugPrint(
          "📦 Inventory Details : ${details.length}",
        );

        // ------------------------------------------------------
        // 3. Upload Inventory Details
        // ------------------------------------------------------

        for (final detail in details) {
          final documentId =
              '${period.periodId}_${detail.barcode}';

          await firestore.uploadInventoryPeriodDetail(
            documentId,
            detail.toMap(),
          );

          debugPrint(
            "✅ Detail Uploaded : "
            "${detail.barcode}",
          );
        }

        // ------------------------------------------------------
        // 4. Mark Period Synced
        //
        // Only mark synced after BOTH:
        //   Period + ALL Details
        // have been uploaded successfully.
        // ------------------------------------------------------

        await inventoryRepository.markPeriodAsSynced(
          period.periodId,
        );

        debugPrint(
          "💾 Inventory Period synced = 1 : "
          "${period.periodId}",
        );

        synced++;
      }

      debugPrint("------------------------------------");
      debugPrint("🎉 Inventory Sync Finished");
      debugPrint(
        "✔ Total Periods Uploaded : $synced",
      );
      debugPrint("====================================");

      return synced;
    } catch (e, s) {
      debugPrint("====================================");
      debugPrint("❌ INVENTORY FIREBASE SYNC ERROR");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint("====================================");

      rethrow;
    }
  }

  // ==========================================================
  // Sync Everything
  // ==========================================================
  //
  // Current flow:
  //
  //   Transactions
  //        +
  //   Inventory
  //        ↓
  //   Firestore
  //
  // Returns total number of synced records/periods.
  // ==========================================================

  Future<int> syncAll() async {
    int totalSynced = 0;

    try {
      debugPrint("====================================");
      debugPrint("☁ FIREBASE FULL SYNC START");
      debugPrint("====================================");

      // ------------------------------------------------------
      // Sales
      // ------------------------------------------------------

      final transactionSynced =
          await syncPendingTransactions();

      totalSynced += transactionSynced;

      // ------------------------------------------------------
      // Inventory
      // ------------------------------------------------------

      final inventorySynced =
          await syncPendingInventory();

      totalSynced += inventorySynced;

      debugPrint("====================================");
      debugPrint("🎉 FIREBASE FULL SYNC FINISHED");
      debugPrint(
        "✔ Total Synced : $totalSynced",
      );
      debugPrint("====================================");

      return totalSynced;
    } catch (e, s) {
      debugPrint("====================================");
      debugPrint("❌ FIREBASE FULL SYNC ERROR");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint("====================================");

      rethrow;
    }
  }
}