/// ------------------------------------------------------------
/// SellTrack
/// File: firebase_service.dart
/// Module: Service
/// Purpose: Firebase Firestore Service
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/transaction_model.dart';

class FirebaseService {
  FirebaseService();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============================================================
  // Test Firestore Connection
  // ============================================================

  Future<bool> testConnection() async {
    try {
      await _firestore.collection('test').doc('connection').set({
        'message': 'SellTrack Connected',
        'created_at': DateTime.now().toIso8601String(),
      });

      debugPrint('🔥 Firestore Connection Success');

      return true;
    } catch (e) {
      debugPrint('❌ Firestore Connection Error: $e');

      return false;
    }
  }

  // ============================================================
  // Upload One Transaction
  // ============================================================

  Future<void> uploadTransaction(
    TransactionModel transaction,
  ) async {
    try {
      await _firestore
          .collection('transactions')
          .doc(transaction.txnNo)
          .set(transaction.toMap());

      debugPrint(
        '☁ Transaction Uploaded : ${transaction.txnNo}',
      );
    } catch (e) {
      debugPrint(
        '❌ Upload Transaction Error : $e',
      );

      rethrow;
    }
  }
}