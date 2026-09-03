/// ------------------------------------------------------------
/// SellTrack
/// File: firestore_service.dart
/// Module: Firebase
/// Purpose: Firestore CRUD Service
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==========================================================
  // Collections
  // ==========================================================

  CollectionReference<Map<String, dynamic>> get transactions =>
      _firestore.collection('transactions');

  CollectionReference<Map<String, dynamic>> get products =>
      _firestore.collection('products');

  CollectionReference<Map<String, dynamic>> get stores =>
      _firestore.collection('stores');

  CollectionReference<Map<String, dynamic>> get msl =>
      _firestore.collection('msl');

  CollectionReference<Map<String, dynamic>> get kpiTargets =>
      _firestore.collection('kpi_targets');

  CollectionReference<Map<String, dynamic>> get inventoryPeriods =>
      _firestore.collection('inventory_period');

  CollectionReference<Map<String, dynamic>> get inventoryPeriodDetails =>
      _firestore.collection('inventory_period_detail');

  // ==========================================================
  // Upload Transaction
  // ==========================================================

  Future<void> uploadTransaction(
    String documentId,
    Map<String, dynamic> data,
  ) async {
    try {
      final uploadData = Map<String, dynamic>.from(data);

      uploadData.remove('id');
      uploadData['sync_status'] = 1;
      uploadData['server_time'] = FieldValue.serverTimestamp();

      debugPrint("====================================");
      debugPrint("☁ FIRESTORE UPLOAD");
      debugPrint("Collection : transactions");
      debugPrint("Document   : $documentId");
      debugPrint("Product    : ${uploadData['product_name']}");
      debugPrint("Barcode    : ${uploadData['barcode']}");
      debugPrint("Qty        : ${uploadData['qty']}");
      debugPrint("Amount     : ${uploadData['amount']}");

      await transactions.doc(documentId).set(uploadData);

      debugPrint("✅ Upload Success");
      debugPrint("====================================");
    } catch (e, s) {
      debugPrint("====================================");
      debugPrint("❌ FIRESTORE UPLOAD FAILED");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint("====================================");

      rethrow;
    }
  }

  // ==========================================================
  // Upload Inventory Period
  // ==========================================================

  Future<void> uploadInventoryPeriod(
    String periodId,
    Map<String, dynamic> data,
  ) async {
    try {
      final uploadData = Map<String, dynamic>.from(data);

      // SQLite local sync field is not used as cloud status.
      uploadData['synced'] = 1;

      // Firebase server timestamp.
      uploadData['server_time'] = FieldValue.serverTimestamp();

      debugPrint("====================================");
      debugPrint("☁ FIRESTORE INVENTORY PERIOD UPLOAD");
      debugPrint("Collection : inventory_period");
      debugPrint("Document   : $periodId");
      debugPrint("Store      : ${uploadData['store_code']}");
      debugPrint("User       : ${uploadData['user_code']}");

      await inventoryPeriods.doc(periodId).set(uploadData);

      debugPrint("✅ Inventory Period Upload Success");
      debugPrint("====================================");
    } catch (e, s) {
      debugPrint("====================================");
      debugPrint("❌ INVENTORY PERIOD UPLOAD FAILED");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint("====================================");

      rethrow;
    }
  }

  // ==========================================================
  // Upload Inventory Period Detail
  // ==========================================================

  Future<void> uploadInventoryPeriodDetail(
    String documentId,
    Map<String, dynamic> data,
  ) async {
    try {
      final uploadData = Map<String, dynamic>.from(data);

      // SQLite local ID must not be used as Cloud document data.
      uploadData.remove('id');

      // Firebase server timestamp.
      uploadData['server_time'] = FieldValue.serverTimestamp();

      debugPrint("====================================");
      debugPrint("☁ FIRESTORE INVENTORY DETAIL UPLOAD");
      debugPrint("Collection : inventory_period_detail");
      debugPrint("Document   : $documentId");
      debugPrint("Period     : ${uploadData['period_id']}");
      debugPrint("Barcode    : ${uploadData['barcode']}");
      debugPrint("Opening    : ${uploadData['opening_qty']}");
      debugPrint("Received   : ${uploadData['received_qty']}");
      debugPrint("Closing    : ${uploadData['closing_qty']}");

      await inventoryPeriodDetails
          .doc(documentId)
          .set(uploadData);

      debugPrint("✅ Inventory Detail Upload Success");
      debugPrint("====================================");
    } catch (e, s) {
      debugPrint("====================================");
      debugPrint("❌ INVENTORY DETAIL UPLOAD FAILED");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint("====================================");

      rethrow;
    }
  }

  // ==========================================================
  // Delete Transaction
  // ==========================================================

  Future<void> deleteTransaction(String documentId) async {
    try {
      await transactions.doc(documentId).delete();

      debugPrint("🗑 Transaction Deleted : $documentId");
    } catch (e, s) {
      debugPrint("❌ Delete Transaction Failed");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);

      rethrow;
    }
  }

  // ==========================================================
  // Read Transactions (One Time)
  // ==========================================================

  Future<QuerySnapshot<Map<String, dynamic>>> getTransactions() async {
    try {
      return await transactions
          .orderBy('txn_datetime', descending: true)
          .get();
    } catch (e, s) {
      debugPrint("❌ Get Transactions Failed");
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);

      rethrow;
    }
  }

  // ==========================================================
  // Watch Transactions (Realtime)
  // ==========================================================

  Stream<QuerySnapshot<Map<String, dynamic>>> watchTransactions() {
    return transactions
        .orderBy('txn_datetime', descending: true)
        .snapshots();
  }

  // ==========================================================
  // Download Products
  // ==========================================================

  Future<QuerySnapshot<Map<String, dynamic>>> getProducts() async {
    return products.get();
  }

  // ==========================================================
  // Download Stores
  // ==========================================================

  Future<QuerySnapshot<Map<String, dynamic>>> getStores() async {
    return stores.get();
  }
// ==========================================================
// Get Store By Code
// ==========================================================

Future<Map<String, dynamic>?> getStoreByCode(
  String storeCode,
) async {
  try {
    final code = storeCode.trim().toUpperCase();

    if (code.isEmpty) {
      return null;
    }

    final snapshot = await stores
        .where('store_code', isEqualTo: code)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return Map<String, dynamic>.from(
      snapshot.docs.first.data(),
    );
  } catch (e, s) {
    debugPrint('❌ Get Store By Code Failed');
    debugPrint(e.toString());
    debugPrintStack(stackTrace: s);

    rethrow;
  }
}
// ==========================================================
// Get KPI Target By User And Month
// ==========================================================

Future<Map<String, dynamic>?> getKpiTargetByUserAndMonth(
  String userCode,
  String monthYear,
) async {
  try {
    final normalizedUser =
        userCode.trim().toUpperCase();

    if (normalizedUser.isEmpty ||
        monthYear.trim().isEmpty) {
      return null;
    }

    final snapshot = await kpiTargets
        .where(
          'user_code',
          isEqualTo: normalizedUser,
        )
        .where(
          'month_year',
          isEqualTo: monthYear.trim(),
        )
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return Map<String, dynamic>.from(
      snapshot.docs.first.data(),
    );
  } catch (e, s) {
    debugPrint(
      '❌ Get KPI Target Failed',
    );

    debugPrint(e.toString());
    debugPrintStack(
      stackTrace: s,
    );

    rethrow;
  }
}
  // ==========================================================
  // Download MSL
  // ==========================================================

  Future<QuerySnapshot<Map<String, dynamic>>> getMSL() async {
    return msl.get();
  }
}