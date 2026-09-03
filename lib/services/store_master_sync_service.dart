/// ------------------------------------------------------------
/// SellTrack
/// File: store_master_sync_service.dart
/// Module: Sync
/// Purpose: Firebase Store Master -> SQLite
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import 'firestore_service.dart';

class StoreMasterSyncService {
  StoreMasterSyncService._();

  static final StoreMasterSyncService instance =
      StoreMasterSyncService._();

  final FirestoreService _firestoreService =
      FirestoreService.instance;

  final DatabaseHelper _databaseHelper =
      DatabaseHelper.instance;

  // ============================================================
  // SYNC
  // ============================================================

  Future<int> syncStores() async {
    try {
      debugPrint('');
      debugPrint('========================================');
      debugPrint('STORE MASTER SYNC');
      debugPrint('Firebase -> SQLite');
      debugPrint('========================================');

      final snapshot =
          await _firestoreService.getStores();

      int synced = 0;

      for (final doc in snapshot.docs) {
        final data = Map<String, dynamic>.from(
          doc.data(),
        );

        // ------------------------------------------------------
        // Firestore document ID fallback
        // ------------------------------------------------------
        if ((data['store_code'] ?? '')
            .toString()
            .trim()
            .isEmpty) {
          data['store_code'] = doc.id;
        }

        final storeCode =
            (data['store_code'] ?? '')
                .toString()
                .trim()
                .toUpperCase();

        if (storeCode.isEmpty) {
          continue;
        }

        await _databaseHelper.upsertStore(data);

        synced++;

        debugPrint(
          'STORE SYNCED: $storeCode | '
          '${data['store_name']}',
        );
      }

      debugPrint(
        'Firebase stores : ${snapshot.docs.length}',
      );

      debugPrint(
        'SQLite synced   : $synced',
      );

      debugPrint('========================================');
      debugPrint('STORE MASTER SYNC DONE');
      debugPrint('========================================');

      return synced;
    } catch (e, stackTrace) {
      debugPrint('');
      debugPrint('========================================');
      debugPrint('STORE MASTER SYNC ERROR');
      debugPrint('========================================');
      debugPrint(e.toString());
      debugPrintStack(stackTrace: stackTrace);
      debugPrint('========================================');

      rethrow;
    }
  }
// ============================================================
// GET STORE NAME BY CODE
// ============================================================

Future<String?> getStoreNameByCode(
  String storeCode,
) async {
  final code = storeCode.trim().toUpperCase();

  if (code.isEmpty) {
    return null;
  }

  // ----------------------------------------------------------
  // WEB
  // Firestore trực tiếp - không dùng SQLite
  // ----------------------------------------------------------

  if (kIsWeb) {
    final storeData =
        await _firestoreService.getStoreByCode(code);

    final storeName =
        storeData?['store_name']?.toString().trim();

    if (storeName != null && storeName.isNotEmpty) {
      return storeName;
    }

    return null;
  }

  // ----------------------------------------------------------
  // MOBILE
  // Giữ nguyên SQLite
  // ----------------------------------------------------------

  final storeData =
      await _databaseHelper.getStoreByCode(code);

  final storeName =
      storeData?['store_name']?.toString().trim();

  if (storeName != null && storeName.isNotEmpty) {
    return storeName;
  }

  return null;
}
}