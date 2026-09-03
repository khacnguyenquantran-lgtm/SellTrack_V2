/// ------------------------------------------------------------
/// SellTrack
/// File: product_sync_service.dart
/// Module: Services
/// Purpose: Sync Product Master Firebase <-> SQLite
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import '../database/product_repository.dart';
import '../models/product_model.dart';
import 'firestore_service.dart';

class ProductSyncService {
  ProductSyncService._();

  static final ProductSyncService instance = ProductSyncService._();

  final FirestoreService _firestoreService =
      FirestoreService.instance;

  final ProductRepository _repository =
      ProductRepository();

  // ==========================================================
  // Upload Product Master: SQLite -> Firebase
  // ==========================================================

  Future<int> uploadProducts(
    List<ProductModel> products,
  ) async {
    if (products.isEmpty) {
      return 0;
    }

    try {
      debugPrint('====================================');
      debugPrint('☁ PRODUCT MASTER UPLOAD');
      debugPrint(
        'Products: ${products.length}',
      );

      final firestore = _firestoreService.products;

      // Firestore batch tối đa 500 operations.
      for (int i = 0; i < products.length; i += 500) {
        final end =
            (i + 500 < products.length)
                ? i + 500
                : products.length;

        final batch = firestore.firestore.batch();

        for (final product in products.sublist(i, end)) {
          final doc =
              firestore.doc(product.barcode.trim());

          batch.set(
            doc,
            product.toMap(),
          );
        }

        await batch.commit();

        debugPrint(
          '☁ Uploaded $i -> $end',
        );
      }

      debugPrint(
        '✅ Product Master Upload Success',
      );
      debugPrint('====================================');

      return products.length;
    } catch (e, s) {
      debugPrint(
        '❌ Product Master Upload Failed',
      );
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);

      rethrow;
    }
  }

  // ==========================================================
  // Download Product Master: Firebase -> SQLite
  // ==========================================================

  Future<int> downloadProducts() async {
    try {
      debugPrint('====================================');
      debugPrint('☁ PRODUCT MASTER DOWNLOAD');
      debugPrint('Firebase -> SQLite');

      final snapshot =
          await _firestoreService.getProducts();

      if (snapshot.docs.isEmpty) {
        debugPrint(
          '⚠ Firebase products is empty',
        );

        return 0;
      }

      final products = <ProductModel>[];

      for (final doc in snapshot.docs) {
        try {
          final data =
              Map<String, dynamic>.from(doc.data());

          // Đảm bảo barcode luôn có giá trị.
          if ((data['barcode'] == null ||
                  data['barcode']
                      .toString()
                      .trim()
                      .isEmpty) &&
              doc.id.isNotEmpty) {
            data['barcode'] = doc.id;
          }

          products.add(
            ProductModel.fromMap(data),
          );
        } catch (e) {
          debugPrint(
            '⚠ Skip invalid product: ${doc.id}',
          );
          debugPrint(e.toString());
        }
      }

      if (products.isEmpty) {
        return 0;
      }

      await _repository.batchUpsert(products);

      final localCount =
          await _repository.count();

      debugPrint(
        'Firebase Products : ${products.length}',
      );
      debugPrint(
        'SQLite Products   : $localCount',
      );
      debugPrint(
        '✅ Product Master Download Success',
      );
      debugPrint('====================================');

      return products.length;
    } catch (e, s) {
      debugPrint(
        '❌ Product Master Download Failed',
      );
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);

      rethrow;
    }
  }
}