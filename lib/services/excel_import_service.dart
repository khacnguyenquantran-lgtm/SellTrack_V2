/// ------------------------------------------------------------
/// SellTrack
/// File: excel_import_service.dart
/// Module: Services
/// Purpose: Read Product Master Excel File
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';

import '../models/product_model.dart';

class ExcelImportService {
  Future<List<ProductModel>> readExcel(File file) async {
    final List<ProductModel> products = [];

    try {
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);

      debugPrint('');
      debugPrint('========================================');
      debugPrint('READING PRODUCT MASTER...');
      debugPrint('========================================');

      for (final sheetName in excel.tables.keys) {
        final sheet = excel.tables[sheetName];

        if (sheet == null) continue;

        debugPrint('Sheet : $sheetName');
        debugPrint('Rows  : ${sheet.rows.length}');

        // ======================================================
        // Header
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
        // 9  Focus 7
        // 10 Focus 8
        // 11 Focus 9
        // ======================================================

        for (int i = 1; i < sheet.rows.length; i++) {
          final row = sheet.rows[i];

          // ----------------------------------------------------
          // Read Text
          // ----------------------------------------------------

          String text(int index) {
            if (index >= row.length) {
              return '';
            }

            final cell = row[index];

            if (cell == null || cell.value == null) {
              return '';
            }

            final value = cell.value;

            // Barcode / SKU dạng số
            if (value is IntCellValue) {
              return value.value.toString();
            }

            if (value is DoubleCellValue) {
              final double d = value.value;

              if (d == d.toInt()) {
                return d.toInt().toString();
              }

              return d.toString();
            }

            if (value is TextCellValue) {
              return value.toString().trim();
            }

            return value.toString().trim();
          }

          // ----------------------------------------------------
          // Read Integer
          // ----------------------------------------------------

          int intValue(int index) {
            return int.tryParse(text(index)) ?? 0;
          }

          // ----------------------------------------------------
          // Read Double
          // ----------------------------------------------------

          double doubleValue(int index) {
            return double.tryParse(text(index)) ?? 0;
          }

          // ----------------------------------------------------
          // Basic Product Data
          // ----------------------------------------------------

          final productName = text(0);
          final barcode = text(1);

          if (productName.isEmpty || barcode.isEmpty) {
            continue;
          }

          // ----------------------------------------------------
          // Focus Data
          // ----------------------------------------------------

          final focus7 = intValue(10);
          final focus8 = intValue(11);
          final focus9 = intValue(12);

          debugPrint(
            'Row ${i + 1} -> '
            'Barcode=$barcode '
            'Name=$productName '
            'Focus7=$focus7 '
            'Focus8=$focus8 '
            'Focus9=$focus9',
          );

          // ----------------------------------------------------
          // Build Product Model
          // ----------------------------------------------------

          products.add(
            ProductModel(
              productName: productName,
              barcode: barcode,
              skuCode: text(2),
              brand: text(3),
              category: text(4),
              uom: text(5),
              cartonQty: intValue(6),
              unitPrice: doubleValue(7),

              // Focus
              focus7: focus7,
              focus8: focus8,
              focus9: focus9,

              isActive:
                  text(8).toLowerCase() != 'inactive',
            ),
          );
        }
      }

      debugPrint('');
      debugPrint('========================================');
      debugPrint(
        'Product Master Loaded : ${products.length} products',
      );
      debugPrint('========================================');

      return products;
    } catch (e, s) {
      debugPrint('');
      debugPrint('========================================');
      debugPrint('EXCEL IMPORT ERROR');
      debugPrint(e.toString());
      debugPrint(s.toString());
      debugPrint('========================================');

      rethrow;
    }
  }
}