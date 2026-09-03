/// ------------------------------------------------------------
/// SellTrack V5
/// File: goods_received_import_service.dart
/// Module: Inventory
/// Purpose: Goods Received Import Engine
///
/// Database Schema Version : V7
/// Architecture            : ADR-001
///
/// Responsibilities:
/// - Prepare Goods Received rows from Excel/import data
/// - Read Nhap 1 -> Nhap 4
/// - Calculate Total GR
/// - Validate import rows
/// - Send validated batch to GoodsReceivedService
///
/// Import Model:
///
/// Barcode | Product Name | Qty | Unit Price | Total
///
/// GR can be entered through:
/// - Nhap 1
/// - Nhap 2
/// - Nhap 3
/// - Nhap 4
///
/// Total GR = Nhap 1 + Nhap 2 + Nhap 3 + Nhap 4
///
/// NOTE:
/// - This class does NOT access SQLite directly.
/// - SQLite access belongs to GoodsReceivedRepository.
/// - Business logic belongs to GoodsReceivedService.
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import 'goods_received_service.dart';

class GoodsReceivedImportService {
  GoodsReceivedImportService._();

  static final GoodsReceivedImportService instance =
      GoodsReceivedImportService._();

  final GoodsReceivedService _service =
      GoodsReceivedService.instance;

  // ============================================================
  // IMPORT BATCH
  // ============================================================

  Future<int> importRows({
    required String periodId,
    required String importBatchId,
    required List<Map<String, dynamic>> rows,
    DateTime? receivedAt,
  }) async {
    if (periodId.trim().isEmpty) {
      throw ArgumentError(
        'Inventory period không được để trống.',
      );
    }

    if (importBatchId.trim().isEmpty) {
      throw ArgumentError(
        'Import batch ID không được để trống.',
      );
    }

    if (rows.isEmpty) {
      throw ArgumentError(
        'File nhập hàng không có dữ liệu.',
      );
    }

    debugPrint('');
    debugPrint('========================================');
    debugPrint('GOODS RECEIVED IMPORT ENGINE');
    debugPrint('Period : $periodId');
    debugPrint('Batch  : $importBatchId');
    debugPrint('Rows   : ${rows.length}');
    debugPrint('========================================');

    final List<Map<String, dynamic>> preparedRows = [];

    for (int index = 0; index < rows.length; index++) {
      final prepared = _prepareRow(
        row: rows[index],
        rowNumber: index + 1,
      );

      // --------------------------------------------------------
      // Ignore completely empty rows
      // --------------------------------------------------------

      if (prepared == null) {
        continue;
      }

      preparedRows.add(prepared);
    }

    if (preparedRows.isEmpty) {
      throw ArgumentError(
        'Không có dòng dữ liệu GR hợp lệ.',
      );
    }

    debugPrint(
      'Valid GR Rows : ${preparedRows.length}',
    );

    final inserted =
        await _service.importGoodsReceivedBatch(
      periodId: periodId,
      importBatchId: importBatchId,
      items: preparedRows,
      receivedAt: receivedAt,
    );

    debugPrint('');
    debugPrint('========================================');
    debugPrint('GOODS RECEIVED IMPORT SUCCESS');
    debugPrint('Batch : $importBatchId');
    debugPrint('Rows  : $inserted');
    debugPrint('========================================');

    return inserted;
  }

  // ============================================================
  // PREPARE ONE ROW
  // ============================================================

  Map<String, dynamic>? _prepareRow({
    required Map<String, dynamic> row,
    required int rowNumber,
  }) {
    // ----------------------------------------------------------
    // Barcode
    // ----------------------------------------------------------

    final barcode = _readString(
      row,
      [
        'barcode',
        'Barcode',
        'BARCODE',
      ],
    );

    // ----------------------------------------------------------
    // Empty row detection
    // ----------------------------------------------------------

    if (barcode.isEmpty && _isEmptyRow(row)) {
      return null;
    }

    if (barcode.isEmpty) {
      throw FormatException(
        'Dòng $rowNumber: Barcode không được để trống.',
      );
    }

    // ----------------------------------------------------------
    // Product information
    // ----------------------------------------------------------

    final skuCode = _readNullableString(
      row,
      [
        'sku_code',
        'SKU Code',
        'SKU',
        'sku',
      ],
    );

    final productName = _readNullableString(
      row,
      [
        'product_name',
        'Product Name',
        'SKU Name',
        'Tên hàng',
        'Tên sản phẩm',
      ],
    );

    // ----------------------------------------------------------
    // Unit Price
    // ----------------------------------------------------------

    final unitPrice = _readDouble(
      row,
      [
        'unit_price',
        'Unit Price',
        'Price',
        'Đơn giá',
      ],
    );

    // ----------------------------------------------------------
    // GR quantities
    //
    // Supported:
    // Nhập 1
    // Nhập 2
    // Nhập 3
    // Nhập 4
    //
    // Also support English/internal column names.
    // ----------------------------------------------------------

    final received1 = _readInt(
      row,
      [
        'received_1',
        'received1',
        'GR1',
        'GR 1',
        'Nhap 1',
        'Nhập 1',
      ],
    );

    final received2 = _readInt(
      row,
      [
        'received_2',
        'received2',
        'GR2',
        'GR 2',
        'Nhap 2',
        'Nhập 2',
      ],
    );

    final received3 = _readInt(
      row,
      [
        'received_3',
        'received3',
        'GR3',
        'GR 3',
        'Nhap 3',
        'Nhập 3',
      ],
    );

    final received4 = _readInt(
      row,
      [
        'received_4',
        'received4',
        'GR4',
        'GR 4',
        'Nhap 4',
        'Nhập 4',
      ],
    );

    // ----------------------------------------------------------
    // Direct Qty support
    //
    // This allows the service to also receive a normalized
    // Excel row containing:
    //
    // qty / received_qty
    //
    // If Nhap 1-4 exist, they take priority.
    // ----------------------------------------------------------

    final directQty = _readInt(
      row,
      [
        'received_qty',
        'qty',
        'Qty',
        'Quantity',
        'Số lượng',
      ],
    );

    final hasSplitQty =
        _containsAnyKey(
          row,
          [
            'received_1',
            'received1',
            'GR1',
            'GR 1',
            'Nhap 1',
            'Nhập 1',
            'received_2',
            'received2',
            'GR2',
            'GR 2',
            'Nhap 2',
            'Nhập 2',
            'received_3',
            'received3',
            'GR3',
            'GR 3',
            'Nhap 3',
            'Nhập 3',
            'received_4',
            'received4',
            'GR4',
            'GR 4',
            'Nhap 4',
            'Nhập 4',
          ],
        );

    final receivedQty = hasSplitQty
        ? received1 +
            received2 +
            received3 +
            received4
        : directQty;

    // ----------------------------------------------------------
    // Validate Qty
    // ----------------------------------------------------------

    if (received1 < 0 ||
        received2 < 0 ||
        received3 < 0 ||
        received4 < 0 ||
        directQty < 0) {
      throw FormatException(
        'Dòng $rowNumber: Số lượng không được âm.',
      );
    }

    if (receivedQty <= 0) {
      throw FormatException(
        'Dòng $rowNumber: GR phải lớn hơn 0.',
      );
    }

    // ----------------------------------------------------------
    // Total Value
    // ----------------------------------------------------------

    final providedTotalValue = _readDouble(
      row,
      [
        'total_value',
        'Total Value',
        'Total',
        'Tổng tiền',
      ],
    );

    final totalValue = providedTotalValue > 0
        ? providedTotalValue
        : unitPrice * receivedQty;

    // ----------------------------------------------------------
    // Debug
    // ----------------------------------------------------------

    debugPrint(
      'GR Row $rowNumber | '
      'Barcode=$barcode | '
      'Qty=$receivedQty | '
      'Price=$unitPrice | '
      'Total=$totalValue',
    );

    // ----------------------------------------------------------
    // Normalized row
    // ----------------------------------------------------------

    return {
      'barcode': barcode,
      'sku_code': skuCode,
      'product_name': productName,
      'received_qty': receivedQty,
      'unit_price': unitPrice,
      'total_value': totalValue,
    };
  }

  // ============================================================
  // VALIDATE ONLY
  //
  // Used later by Preview UI before Confirm Import.
  // ============================================================

  Future<List<Map<String, dynamic>>> validateRows({
    required List<Map<String, dynamic>> rows,
  }) async {
    if (rows.isEmpty) {
      throw ArgumentError(
        'Không có dữ liệu để validate.',
      );
    }

    final List<Map<String, dynamic>> validRows = [];

    for (int index = 0; index < rows.length; index++) {
      final prepared = _prepareRow(
        row: rows[index],
        rowNumber: index + 1,
      );

      if (prepared != null) {
        validRows.add(prepared);
      }
    }

    return validRows;
  }

  // ============================================================
  // CALCULATE TOTAL GR
  // ============================================================

  int calculateTotalReceived({
    required Map<String, dynamic> row,
  }) {
    final received1 = _readInt(
      row,
      [
        'received_1',
        'received1',
        'GR1',
        'GR 1',
        'Nhap 1',
        'Nhập 1',
      ],
    );

    final received2 = _readInt(
      row,
      [
        'received_2',
        'received2',
        'GR2',
        'GR 2',
        'Nhap 2',
        'Nhập 2',
      ],
    );

    final received3 = _readInt(
      row,
      [
        'received_3',
        'received3',
        'GR3',
        'GR 3',
        'Nhap 3',
        'Nhập 3',
      ],
    );

    final received4 = _readInt(
      row,
      [
        'received_4',
        'received4',
        'GR4',
        'GR 4',
        'Nhap 4',
        'Nhập 4',
      ],
    );

    final hasSplitQty =
        _containsAnyKey(
      row,
      [
        'received_1',
        'received1',
        'GR1',
        'GR 1',
        'Nhap 1',
        'Nhập 1',
        'received_2',
        'received2',
        'GR2',
        'GR 2',
        'Nhap 2',
        'Nhập 2',
        'received_3',
        'received3',
        'GR3',
        'GR 3',
        'Nhap 3',
        'Nhập 3',
        'received_4',
        'received4',
        'GR4',
        'GR 4',
        'Nhap 4',
        'Nhập 4',
      ],
    );

    if (hasSplitQty) {
      return received1 +
          received2 +
          received3 +
          received4;
    }

    return _readInt(
      row,
      [
        'received_qty',
        'qty',
        'Qty',
        'Quantity',
        'Số lượng',
      ],
    );
  }

  // ============================================================
  // STRING READER
  // ============================================================

  String _readString(
    Map<String, dynamic> row,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (!row.containsKey(key)) {
        continue;
      }

      final value = row[key];

      if (value == null) {
        continue;
      }

      final text = value.toString().trim();

      if (text.isNotEmpty) {
        return text;
      }
    }

    return '';
  }

  // ============================================================
  // NULLABLE STRING READER
  // ============================================================

  String? _readNullableString(
    Map<String, dynamic> row,
    List<String> keys,
  ) {
    final value = _readString(row, keys);

    if (value.isEmpty) {
      return null;
    }

    return value;
  }

  // ============================================================
  // INTEGER READER
  // ============================================================

  int _readInt(
    Map<String, dynamic> row,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (!row.containsKey(key)) {
        continue;
      }

      final value = row[key];

      if (value == null) {
        continue;
      }

      if (value is int) {
        return value;
      }

      if (value is num) {
        return value.toInt();
      }

      final text = value.toString().trim();

      if (text.isEmpty) {
        return 0;
      }

      final parsedInt = int.tryParse(text);

      if (parsedInt != null) {
        return parsedInt;
      }

      final parsedDouble = double.tryParse(text);

      if (parsedDouble != null) {
        return parsedDouble.toInt();
      }

      throw FormatException(
        'Giá trị số không hợp lệ: $value',
      );
    }

    return 0;
  }

  // ============================================================
  // DOUBLE READER
  // ============================================================

  double _readDouble(
    Map<String, dynamic> row,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (!row.containsKey(key)) {
        continue;
      }

      final value = row[key];

      if (value == null) {
        continue;
      }

      if (value is double) {
        return value;
      }

      if (value is num) {
        return value.toDouble();
      }

      final text = value.toString().trim();

      if (text.isEmpty) {
        return 0;
      }

      final parsed = double.tryParse(text);

      if (parsed != null) {
        return parsed;
      }

      throw FormatException(
        'Giá trị tiền không hợp lệ: $value',
      );
    }

    return 0;
  }

  // ============================================================
  // CHECK KEY
  // ============================================================

  bool _containsAnyKey(
    Map<String, dynamic> row,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (row.containsKey(key)) {
        return true;
      }
    }

    return false;
  }

  // ============================================================
  // EMPTY ROW
  // ============================================================

  bool _isEmptyRow(
    Map<String, dynamic> row,
  ) {
    for (final value in row.values) {
      if (value == null) {
        continue;
      }

      if (value.toString().trim().isNotEmpty) {
        return false;
      }
    }

    return true;
  }
}