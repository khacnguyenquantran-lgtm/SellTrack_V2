/// ------------------------------------------------------------
/// SellTrack V5
/// File: Inventory_Service.dart
/// Module: Inventory
/// Purpose: Inventory Business Logic
///
/// Database Schema Version : V6
/// Architecture            : ADR-001
///
/// Responsibilities:
/// - Inventory Period lifecycle
/// - Opening Inventory
/// - Closing Inventory
/// - Inventory Period Detail
/// - Legacy compatibility
///
/// Architecture:
///
/// UI
///  ↓
/// InventoryService
///  ↓
/// InventoryRepository
///  ↓
/// SQLite
///
/// ------------------------------------------------------------

import 'package:flutter/foundation.dart';

import '../models/inventory_model.dart';
import '../models/inventory_period_model.dart';
import '../models/inventory_period_detail_model.dart';

import 'inventory_repository.dart';

class InventoryService {
  InventoryService._();

  static final InventoryService instance = InventoryService._();

  final InventoryRepository _repository = InventoryRepository.instance;

  // ============================================================
  // OPEN INVENTORY PERIOD
  // ============================================================

  /// Get currently OPEN period.
  ///
  /// If no OPEN period exists, create a new one.
  ///
  /// This guarantees that the PG always works
  /// inside one active inventory period.
  Future<InventoryPeriodModel> getOrCreateOpenPeriod({
    required String storeCode,
    required String userCode,
  }) async {
    final existing = await _repository.getOpenPeriod(
      storeCode: storeCode,
      userCode: userCode,
    );

    if (existing != null) {
      debugPrint(
        'InventoryService: Existing OPEN period '
        '${existing.periodId}',
      );

      return existing;
    }

    final now = DateTime.now();

    final periodId =
        'INV_${storeCode}_${userCode}_${now.millisecondsSinceEpoch}';

    final period = InventoryPeriodModel(
      periodId: periodId,
      storeCode: storeCode,
      userCode: userCode,
      periodName:
          'Inventory ${now.year}-${now.month.toString().padLeft(2, '0')}',
      periodStart: now,
      periodEnd: null,
      status: 'OPEN',
      createdAt: now,
      closedAt: null,
      synced: 0,
    );

    await _repository.createPeriod(period);

    debugPrint(
      'InventoryService: New OPEN period $periodId',
    );

    return period;
  }

  // ============================================================
  // GET OPEN PERIOD
  // ============================================================

  Future<InventoryPeriodModel?> getOpenPeriod({
    required String storeCode,
    required String userCode,
  }) async {
    return _repository.getOpenPeriod(
      storeCode: storeCode,
      userCode: userCode,
    );
  }

  // ============================================================
  // GET PERIOD BY ID
  // ============================================================

  Future<InventoryPeriodModel?> getPeriod(
    String periodId,
  ) async {
    return _repository.getPeriodById(
      periodId,
    );
  }

  // ============================================================
  // SAVE OPENING INVENTORY
  // ============================================================

  /// Save Opening Inventory for one SKU.
  ///
  /// Rules:
  /// - There must be an OPEN period.
  /// - One barcode = one row per period.
  /// - Re-scan same barcode updates opening quantity.
  Future<void> saveOpening({
    required String storeCode,
    required String userCode,
    required String barcode,
    required String skuCode,
    required String productName,
    required int openingQty,
    DateTime? scanTime,
  }) async {
    if (barcode.trim().isEmpty) {
      throw ArgumentError(
        'Barcode không được để trống.',
      );
    }

    if (openingQty < 0) {
      throw ArgumentError(
        'Số lượng tồn không được âm.',
      );
    }

    final period = await getOrCreateOpenPeriod(
      storeCode: storeCode,
      userCode: userCode,
    );

    if (period.status != 'OPEN') {
      throw StateError(
        'Inventory period không còn OPEN.',
      );
    }

    await _repository.saveOpening(
      periodId: period.periodId,
      barcode: barcode.trim(),
      skuCode: skuCode.trim(),
      productName: productName.trim(),
      openingQty: openingQty,
      scanTime: scanTime,
    );

    debugPrint(
      '========================================',
    );
    debugPrint(
      'OPENING INVENTORY SAVED',
    );
    debugPrint(
      'Period ID   : ${period.periodId}',
    );
    debugPrint(
      'Barcode     : ${barcode.trim()}',
    );
    debugPrint(
      'SKU         : ${skuCode.trim()}',
    );
    debugPrint(
      'Opening Qty : $openingQty',
    );
    debugPrint(
      '========================================',
    );
  }

  // ============================================================
  // SAVE CLOSING INVENTORY
  // ============================================================

  /// Save Closing Inventory for one SKU.
  Future<void> saveClosing({
    required String storeCode,
    required String userCode,
    required String barcode,
    required String skuCode,
    required String productName,
    required int closingQty,
    DateTime? scanTime,
  }) async {
    if (barcode.trim().isEmpty) {
      throw ArgumentError(
        'Barcode không được để trống.',
      );
    }

    if (closingQty < 0) {
      throw ArgumentError(
        'Số lượng tồn không được âm.',
      );
    }

    final period = await _repository.getOpenPeriod(
      storeCode: storeCode,
      userCode: userCode,
    );

    if (period == null) {
      throw StateError(
        'Không tìm thấy kỳ kiểm tồn đang mở.',
      );
    }

    if (period.status != 'OPEN') {
      throw StateError(
        'Inventory period không còn OPEN.',
      );
    }

    await _repository.saveClosing(
      periodId: period.periodId,
      barcode: barcode.trim(),
      skuCode: skuCode.trim(),
      productName: productName.trim(),
      closingQty: closingQty,
      scanTime: scanTime,
    );

    debugPrint(
      '========================================',
    );
    debugPrint(
      'CLOSING INVENTORY SAVED',
    );
    debugPrint(
      'Period ID   : ${period.periodId}',
    );
    debugPrint(
      'Barcode     : ${barcode.trim()}',
    );
    debugPrint(
      'SKU         : ${skuCode.trim()}',
    );
    debugPrint(
      'Closing Qty : $closingQty',
    );
    debugPrint(
      '========================================',
    );
  }

  // ============================================================
  // GET PERIOD DETAILS
  // ============================================================

  Future<List<InventoryPeriodDetailModel>>
      getPeriodDetails(
    String periodId,
  ) async {
    return _repository.getDetailsByPeriod(
      periodId,
    );
  }

  // ============================================================
  // GET ONE SKU DETAIL
  // ============================================================

  Future<InventoryPeriodDetailModel?> getDetail({
    required String periodId,
    required String barcode,
  }) async {
    return _repository.getDetailByBarcode(
      periodId: periodId,
      barcode: barcode,
    );
  }

  // ============================================================
  // CALCULATE THEORETICAL SELL-OUT
  // ============================================================

  int calculateTheoreticalSellout(
    InventoryPeriodDetailModel detail,
  ) {
    return _repository.calculateTheoreticalSellout(
      detail,
    );
  }

  // ============================================================
  // CALCULATE ALL THEORETICAL SELL-OUT
  // ============================================================

  Future<int> calculatePeriodTheoreticalSellout(
    String periodId,
  ) async {
    final details =
        await _repository.getDetailsByPeriod(
      periodId,
    );

    int total = 0;

    for (final detail in details) {
      total += calculateTheoreticalSellout(
        detail,
      );
    }

    return total;
  }

  // ============================================================
  // CLOSE INVENTORY PERIOD
  // ============================================================

  Future<void> closePeriod({
    required String periodId,
  }) async {
    final period =
        await _repository.getPeriodById(
      periodId,
    );

    if (period == null) {
      throw StateError(
        'Không tìm thấy inventory period.',
      );
    }

    if (period.status != 'OPEN') {
      throw StateError(
        'Inventory period không ở trạng thái OPEN.',
      );
    }

    final now = DateTime.now();

    await _repository.closePeriod(
      periodId: periodId,
      closedAt: now,
    );

    debugPrint(
      'InventoryService: Period CLOSED $periodId',
    );
  }

  // ============================================================
  // COUNT SCANNED PRODUCTS
  // ============================================================

  Future<int> getScannedProductCount(
    String periodId,
  ) async {
    return _repository.getDetailCount(
      periodId,
    );
  }

  // ============================================================
  // UPDATE RECEIVED QUANTITY
  // ============================================================

  Future<void> updateReceivedQty({
    required String periodId,
    required String barcode,
    required int receivedQty,
  }) async {
    if (receivedQty < 0) {
      throw ArgumentError(
        'Received quantity không được âm.',
      );
    }

    await _repository.updateReceivedQty(
      periodId: periodId,
      barcode: barcode,
      receivedQty: receivedQty,
    );
  }

  // ============================================================
  // LEGACY COMPATIBILITY METHOD
  // ============================================================

  /// Compatibility method for the current InventoryScanScreen.
  ///
  /// IMPORTANT:
  /// This method NO LONGER writes to the legacy `inventory` table.
  ///
  /// It redirects the old UI call:
  ///
  /// InventoryService.instance.saveInventory(...)
  ///
  /// into the new V6 Opening Inventory engine:
  ///
  /// InventoryService.saveOpening()
  ///
  /// Therefore:
  ///
  /// UI
  ///  ↓
  /// saveInventory()
  ///  ↓
  /// saveOpening()
  ///  ↓
  /// InventoryRepository
  ///  ↓
  /// inventory_period_detail
  ///
  Future<void> saveInventory(
    InventoryModel inventory,
  ) async {
    if (inventory.barcode.trim().isEmpty) {
      throw ArgumentError(
        'Barcode không được để trống.',
      );
    }

    if (inventory.qty < 0) {
      throw ArgumentError(
        'Số lượng tồn không được âm.',
      );
    }

    await saveOpening(
      storeCode: inventory.storeCode,
      userCode: inventory.userCode,
      barcode: inventory.barcode,
      skuCode: inventory.skuCode,
      productName: inventory.productName,
      openingQty: inventory.qty,
      scanTime: inventory.createdAt,
    );

    debugPrint(
      'InventoryService: saveInventory() '
      'redirected to Opening Inventory.',
    );
  }
}