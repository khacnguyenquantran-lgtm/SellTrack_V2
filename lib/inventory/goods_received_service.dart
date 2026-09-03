/// ------------------------------------------------------------
/// SellTrack V5
/// File: goods_received_service.dart
/// Module: Inventory
/// Purpose: Goods Received Business Logic
///
/// Database Schema Version : V7
/// Architecture            : ADR-001
///
/// Responsibilities:
/// - Validate Goods Received data
/// - Import GR batch
/// - Prevent invalid quantities
/// - Query GR totals
///
/// Architecture:
///
/// UI
///  ↓
/// GoodsReceivedService
///  ↓
/// GoodsReceivedRepository
///  ↓
/// SQLite
///
/// NOTE:
/// - Excel parsing will be added in the Import layer.
/// - UI must NOT access SQLite directly.
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import 'goods_received_repository.dart';

class GoodsReceivedService {
  GoodsReceivedService._();

  static final GoodsReceivedService instance =
      GoodsReceivedService._();

  final GoodsReceivedRepository _repository =
      GoodsReceivedRepository.instance;

  // ============================================================
  // IMPORT GOODS RECEIVED BATCH
  // ============================================================

  Future<int> importGoodsReceivedBatch({
    required String periodId,
    required String importBatchId,
    required List<Map<String, dynamic>> items,
    DateTime? receivedAt,
  }) async {
    // ----------------------------------------------------------
    // Validate Period
    // ----------------------------------------------------------

    if (periodId.trim().isEmpty) {
      throw ArgumentError(
        'Inventory period không được để trống.',
      );
    }

    // ----------------------------------------------------------
    // Validate Batch
    // ----------------------------------------------------------

    if (importBatchId.trim().isEmpty) {
      throw ArgumentError(
        'Import batch ID không được để trống.',
      );
    }

    // ----------------------------------------------------------
    // Validate Items
    // ----------------------------------------------------------

    if (items.isEmpty) {
      throw ArgumentError(
        'File nhập hàng không có dữ liệu.',
      );
    }

    for (int i = 0; i < items.length; i++) {
      final item = items[i];

      final barcode =
          (item['barcode'] ?? '').toString().trim();

      final qty =
          (item['received_qty'] as num?)?.toInt() ?? 0;

      if (barcode.isEmpty) {
        throw ArgumentError(
          'Dòng ${i + 1}: Barcode không được để trống.',
        );
      }

      if (qty <= 0) {
        throw ArgumentError(
          'Dòng ${i + 1}: Qty phải lớn hơn 0.',
        );
      }
    }

    // ----------------------------------------------------------
    // Save Batch
    // ----------------------------------------------------------

    debugPrint('========================================');
    debugPrint('GOODS RECEIVED IMPORT');
    debugPrint('Period : $periodId');
    debugPrint('Batch  : $importBatchId');
    debugPrint('Rows   : ${items.length}');
    debugPrint('========================================');

    final inserted =
        await _repository.insertGoodsReceivedBatch(
      periodId: periodId,
      importBatchId: importBatchId,
      items: items,
      receivedAt: receivedAt,
    );

    debugPrint('========================================');
    debugPrint('GOODS RECEIVED IMPORT SUCCESS');
    debugPrint('Batch : $importBatchId');
    debugPrint('Rows  : $inserted');
    debugPrint('========================================');

    return inserted;
  }

  // ============================================================
  // SAVE ONE GOODS RECEIVED TRANSACTION
  // ============================================================

  /// Used by PG scan flow.
  /// Each scan/save is stored as a separate transaction with
  /// its own receivedAt timestamp.
  Future<int> saveGoodsReceived({
    required String periodId,
    required String importBatchId,
    required String barcode,
    String? skuCode,
    String? productName,
    required int receivedQty,
    double unitPrice = 0,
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

    if (barcode.trim().isEmpty) {
      throw ArgumentError(
        'Barcode không được để trống.',
      );
    }

    if (receivedQty <= 0) {
      throw ArgumentError(
        'Số lượng nhập phải lớn hơn 0.',
      );
    }

    if (unitPrice < 0) {
      throw ArgumentError(
        'Đơn giá không được âm.',
      );
    }

    final totalValue = unitPrice * receivedQty;

    debugPrint('========================================');
    debugPrint('SAVE ONE GOODS RECEIVED');
    debugPrint('Period : $periodId');
    debugPrint('Batch  : $importBatchId');
    debugPrint('Barcode: ${barcode.trim()}');
    debugPrint('Qty    : $receivedQty');
    debugPrint('Price  : $unitPrice');
    debugPrint('Total  : $totalValue');
    debugPrint('========================================');

    return _repository.insertGoodsReceived(
      periodId: periodId,
      importBatchId: importBatchId,
      barcode: barcode.trim(),
      skuCode: skuCode?.trim(),
      productName: productName?.trim(),
      receivedQty: receivedQty,
      unitPrice: unitPrice,
      totalValue: totalValue,
      receivedAt: receivedAt,
    );
  }

  // ============================================================
  // GET TOTAL RECEIVED
  // ============================================================

  Future<int> getTotalReceived({
    required String periodId,
  }) async {
    return _repository.getTotalGoodsReceived(
      periodId: periodId,
    );
  }

  // ============================================================
  // GET TOTAL RECEIVED BY BARCODE
  // ============================================================

  Future<int> getReceivedQtyByBarcode({
    required String periodId,
    required String barcode,
  }) async {
    final cleanBarcode = barcode.trim();

    if (cleanBarcode.isEmpty) {
      throw ArgumentError(
        'Barcode không được để trống.',
      );
    }

    return _repository.getTotalGoodsReceivedByBarcode(
      periodId: periodId,
      barcode: cleanBarcode,
    );
  }

  // ============================================================
  // GET TOTAL VALUE
  // ============================================================

  Future<double> getTotalReceivedValue({
    required String periodId,
  }) async {
    return _repository.getTotalGoodsReceivedValue(
      periodId: periodId,
    );
  }

  // ============================================================
  // GET GR BY BARCODE
  // ============================================================

  Future<List<Map<String, dynamic>>> getByBarcode({
    required String periodId,
    required String barcode,
  }) async {
    final cleanBarcode = barcode.trim();

    if (cleanBarcode.isEmpty) {
      throw ArgumentError(
        'Barcode không được để trống.',
      );
    }

    return _repository.getGoodsReceivedByBarcode(
      periodId: periodId,
      barcode: cleanBarcode,
    );
  }

  // ============================================================
  // GET GR BY PERIOD
  // ============================================================

  Future<List<Map<String, dynamic>>> getByPeriod({
    required String periodId,
  }) async {
    if (periodId.trim().isEmpty) {
      throw ArgumentError(
        'Inventory period không được để trống.',
      );
    }

    return _repository.getGoodsReceivedByPeriod(
      periodId: periodId,
    );
  }

  // ============================================================
  // GET IMPORT BATCHES
  // ============================================================

  Future<List<Map<String, dynamic>>> getImportBatches({
    required String periodId,
  }) async {
    if (periodId.trim().isEmpty) {
      throw ArgumentError(
        'Inventory period không được để trống.',
      );
    }

    return _repository.getImportBatches(
      periodId: periodId,
    );
  }
}