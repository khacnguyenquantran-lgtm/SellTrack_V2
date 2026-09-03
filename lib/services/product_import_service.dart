/// ------------------------------------------------------------
/// SellTrack
/// File: product_import_service.dart
/// Module: Services
/// Purpose: Import Product Master into SQLite + Firebase
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'dart:io';

import 'package:flutter/foundation.dart';

import '../database/product_repository.dart';
import '../models/product_model.dart';
import 'excel_import_service.dart';
import 'product_sync_service.dart';

class ProductImportService {
  ProductImportService();

  final ExcelImportService _excelService = ExcelImportService();
  final ProductRepository _repository = ProductRepository();

  Future<ImportResult> importProducts(File file) async {
    final stopwatch = Stopwatch()..start();

    try {
      debugPrint("");
      debugPrint("========================================");
      debugPrint("START PRODUCT IMPORT");
      debugPrint("========================================");

      //------------------------------------
      // STEP 1 : Read Excel
      //------------------------------------
      final List<ProductModel> products =
          await _excelService.readExcel(file);

      debugPrint(
        "Excel Loaded : ${products.length} products",
      );

      if (products.isEmpty) {
        throw Exception(
          "Excel file does not contain any valid products.",
        );
      }

      //------------------------------------
      // STEP 2 : Save SQLite
      //------------------------------------
      await _repository.batchUpsert(products);

      final count = await _repository.count();

      debugPrint(
        "AFTER LOCAL IMPORT COUNT = $count",
      );

      //------------------------------------
      // STEP 3 : Upload Firebase
      //------------------------------------
      final uploaded =
          await ProductSyncService.instance.uploadProducts(
        products,
      );

      debugPrint(
        "FIREBASE UPLOADED = $uploaded",
      );

      //------------------------------------
      // STEP 4 : Import Summary
      //------------------------------------
      stopwatch.stop();

      debugPrint("----------------------------------------");
      debugPrint("IMPORT SUMMARY");
      debugPrint("----------------------------------------");
      debugPrint(
        "Excel Rows      : ${products.length}",
      );
      debugPrint(
        "Imported        : ${products.length}",
      );
      debugPrint(
        "Firebase Upload : $uploaded",
      );
      debugPrint(
        "Failed          : 0",
      );
      debugPrint(
        "Database Total  : $count",
      );
      debugPrint(
        "Duration        : ${stopwatch.elapsedMilliseconds} ms",
      );
      debugPrint("========================================");
      debugPrint("");

      return ImportResult(
        totalRows: products.length,
        imported: products.length,
        updated: 0,
        failed: 0,
        databaseCount: count,
        duration: stopwatch.elapsed,
      );
    } catch (e, stackTrace) {
      stopwatch.stop();

      debugPrint("");
      debugPrint("========================================");
      debugPrint("PRODUCT IMPORT ERROR");
      debugPrint("========================================");
      debugPrint(e.toString());
      debugPrintStack(
        stackTrace: stackTrace,
      );
      debugPrint("========================================");

      rethrow;
    }
  }
}

class ImportResult {
  final int totalRows;
  final int imported;
  final int updated;
  final int failed;
  final int databaseCount;
  final Duration duration;

  const ImportResult({
    required this.totalRows,
    required this.imported,
    required this.updated,
    required this.failed,
    required this.databaseCount,
    required this.duration,
  });

  @override
  String toString() {
    return '''
ImportResult(
  totalRows: $totalRows,
  imported: $imported,
  updated: $updated,
  failed: $failed,
  databaseCount: $databaseCount,
  duration: ${duration.inMilliseconds} ms
)
''';
  }
}