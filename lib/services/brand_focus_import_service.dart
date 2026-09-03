/// ------------------------------------------------------------
/// SellTrack
/// File: brand_focus_import_service.dart
/// Module: Services
/// Purpose: Import Brand Focus into Product Master
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../database/product_repository.dart';
import '../models/product_model.dart';
import 'excel_import_service.dart';

class BrandFocusImportService {
  BrandFocusImportService();

  final ExcelImportService _excelService = ExcelImportService();

  final ProductRepository _repository = ProductRepository();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // ============================================================
  // Import Brand Focus
  //
  // Excel structure:
  //
  // 0  SKU Name
  // 1  Barcode
  // 2  SKU Code
  // 3  Brand
  // 4  Category
  // 5  UOM
  // 6  Carton Qty
  // 7  Unit Price
  // 8  Status
  // 9  MSL
  // 10 Focus 7
  // 11 Focus 8
  // 12 Focus 9
  //
  // Flow:
  //
  // Excel
  //   ↓
  // ProductModel
  //   ↓
  // ┌───────────────┐
  // ↓               ↓
  // SQLite       Firestore
  // ↓               ↓
  // PG              CDS
  //
  // Firestore:
  // - Collection: products
  // - Document ID: barcode
  // - Existing product -> update
  // - New product      -> create
  // - merge: true      -> preserve existing fields
  // ============================================================

  Future<BrandFocusImportResult> importBrandFocus(
    File file,
  ) async {
    final stopwatch = Stopwatch()..start();

    int updated = 0;
    int notFound = 0;

    int firestoreUpdated = 0;
    int firestoreNotFound = 0;

    try {
      debugPrint('');
      debugPrint('========================================');
      debugPrint('START BRAND FOCUS IMPORT');
      debugPrint('========================================');

      // ----------------------------------------------------------
      // STEP 1 : Read Excel
      // ----------------------------------------------------------

      final List<ProductModel> products =
          await _excelService.readExcel(file);

      debugPrint(
        'Excel Loaded : ${products.length} products',
      );

      if (products.isEmpty) {
        throw Exception(
          'Excel file does not contain any valid products.',
        );
      }

      // ----------------------------------------------------------
      // STEP 2 : Update SQLite Focus
      // ----------------------------------------------------------

      debugPrint('');
      debugPrint('----------------------------------------');
      debugPrint('UPDATE BRAND FOCUS TO SQLITE');
      debugPrint('----------------------------------------');

      for (final product in products) {
        final result =
            await _repository.updateFocusByBarcode(
          barcode: product.barcode,
          focus7: product.focus7,
          focus8: product.focus8,
          focus9: product.focus9,
        );

        if (result > 0) {
          updated++;

          debugPrint(
            'SQLITE UPDATED -> '
            'Barcode=${product.barcode} '
            'Focus7=${product.focus7} '
            'Focus8=${product.focus8} '
            'Focus9=${product.focus9}',
          );
        } else {
          notFound++;

          debugPrint(
            'SQLITE NOT FOUND -> '
            'Barcode=${product.barcode}',
          );
        }
      }

      // ----------------------------------------------------------
      // STEP 3 : Upsert Product Master to Firestore
      //
      // Document ID = Barcode
      //
      // Existing document:
      //     UPDATE
      //
      // Missing document:
      //     CREATE
      //
      // merge: true:
      //     Preserve any existing Firestore fields.
      // ----------------------------------------------------------

      debugPrint('');
      debugPrint('----------------------------------------');
      debugPrint('SYNC PRODUCT MASTER TO FIRESTORE');
      debugPrint('----------------------------------------');

      final WriteBatch batch = _firestore.batch();

      for (final product in products) {
        final barcode = product.barcode.trim();

        if (barcode.isEmpty) {
          debugPrint(
            'FIRESTORE SKIP -> Empty barcode',
          );
          continue;
        }

        final docRef = _firestore
            .collection('products')
            .doc(barcode);

        batch.set(
          docRef,
          {
            // ----------------------------------------------------
            // Product Master
            // ----------------------------------------------------

            'barcode': product.barcode,
            'sku_code': product.skuCode,
            'product_name': product.productName,
            'brand': product.brand,
            'category': product.category,
            'uom': product.uom,
            'carton_qty': product.cartonQty,
            'unit_price': product.unitPrice,
            'is_active': product.isActive,

            // ----------------------------------------------------
            // Brand Focus
            // ----------------------------------------------------

            'focus_7': product.focus7,
            'focus_8': product.focus8,
            'focus_9': product.focus9,
          },
          SetOptions(merge: true),
        );

        firestoreUpdated++;

        debugPrint(
          'FIRESTORE UPSERT -> '
          'Barcode=$barcode '
          'Focus7=${product.focus7} '
          'Focus8=${product.focus8} '
          'Focus9=${product.focus9}',
        );
      }

      // Commit Firestore batch
      if (firestoreUpdated > 0) {
        await batch.commit();

        debugPrint(
          'FIRESTORE BATCH COMMIT SUCCESS -> '
          '$firestoreUpdated products',
        );
      }

      // ----------------------------------------------------------
      // STEP 4 : Database Count
      // ----------------------------------------------------------

      final databaseCount =
          await _repository.count();

      stopwatch.stop();

      // ----------------------------------------------------------
      // SUMMARY
      // ----------------------------------------------------------

      debugPrint('');
      debugPrint('========================================');
      debugPrint('BRAND FOCUS IMPORT SUMMARY');
      debugPrint('========================================');

      debugPrint(
        'Excel Rows          : ${products.length}',
      );

      debugPrint(
        'SQLite Updated      : $updated',
      );

      debugPrint(
        'SQLite Not Found    : $notFound',
      );

      debugPrint(
        'Firestore Updated   : $firestoreUpdated',
      );

      debugPrint(
        'Firestore Not Found : $firestoreNotFound',
      );

      debugPrint(
        'Database Total      : $databaseCount',
      );

      debugPrint(
        'Duration            : '
        '${stopwatch.elapsedMilliseconds} ms',
      );

      debugPrint('========================================');
      debugPrint('');

      return BrandFocusImportResult(
        totalRows: products.length,
        imported: products.length,
        updated: updated,
        notFound: notFound,
        firestoreUpdated: firestoreUpdated,
        firestoreNotFound: firestoreNotFound,
        databaseCount: databaseCount,
        duration: stopwatch.elapsed,
      );
    } catch (e, stackTrace) {
      stopwatch.stop();

      debugPrint('');
      debugPrint('========================================');
      debugPrint('BRAND FOCUS IMPORT ERROR');
      debugPrint('========================================');

      debugPrint(e.toString());
      debugPrint(stackTrace.toString());

      debugPrint('========================================');
      debugPrint('');

      rethrow;
    }
  }
}

// ============================================================
// Import Result
// ============================================================

class BrandFocusImportResult {
  final int totalRows;
  final int imported;
  final int updated;
  final int notFound;

  final int firestoreUpdated;
  final int firestoreNotFound;

  final int databaseCount;
  final Duration duration;

  const BrandFocusImportResult({
    required this.totalRows,
    required this.imported,
    required this.updated,
    required this.notFound,
    required this.firestoreUpdated,
    required this.firestoreNotFound,
    required this.databaseCount,
    required this.duration,
  });

  @override
  String toString() {
    return '''
BrandFocusImportResult(
totalRows: $totalRows,
imported: $imported,
updated: $updated,
notFound: $notFound,
firestoreUpdated: $firestoreUpdated,
firestoreNotFound: $firestoreNotFound,
databaseCount: $databaseCount,
duration: ${duration.inMilliseconds} ms
)
''';
  }
}