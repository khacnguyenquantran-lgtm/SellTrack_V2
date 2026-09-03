/// ------------------------------------------------------------
/// SellTrack
/// File: daily_report_repository.dart
/// Module: Repository
/// Purpose: Daily Report Repository
///
/// Database Schema Version : V9
/// ------------------------------------------------------------

import '../services/transaction_service.dart';
import '../models/transaction_model.dart';
import '../inventory/inventory_repository.dart';
import '../services/product_service.dart';
import '../database/product_repository.dart';
import '../database/kpi_target_repository.dart';
import '../screens/report/report_data.dart';
import '../screens/report/report_product.dart';

class DailyReportRepository {
  DailyReportRepository();

  final TransactionService _transactionService =
      TransactionService.instance;

  final InventoryRepository _inventoryRepository =
      InventoryRepository.instance;

  final ProductService _productService =
      ProductService.instance;

  final ProductRepository _productRepository =
      ProductRepository();

  final KpiTargetRepository _kpiTargetRepository =
      KpiTargetRepository();

  // ============================================================
  // Get Today Report
  // ============================================================

  Future<ReportData> getTodayReport({
    required String storeCode,
    required String userCode,
  }) async {
    // ==========================================================
    // SALES
    // ==========================================================

    final List<TransactionModel> transactions =
        await _transactionService.getTodayTransactions(
           userCode: userCode,
           storeCode: storeCode,
           );

    final Map<String, ReportProduct> productMap = {};

    double totalSales = 0;

    // ==========================================================
    // BRAND FOCUS SALES
    // ==========================================================

    double brandFocusSales = 0;

    final month = DateTime.now().month;

    String? focusColumn;

    if (month == 7) {
      focusColumn = 'focus_7';
    } else if (month == 8) {
      focusColumn = 'focus_8';
    } else if (month == 9) {
      focusColumn = 'focus_9';
    }

    // ==========================================================
    // PROCESS SALES
    // ==========================================================

    for (final txn in transactions) {
      totalSales += txn.amount;

      // --------------------------------------------------------
      // Normal Sales Product Summary
      // --------------------------------------------------------

      if (productMap.containsKey(txn.barcode)) {
        final current =
            productMap[txn.barcode]!;

        productMap[txn.barcode] =
            ReportProduct(
          name: current.name,
          barcode: current.barcode,
          qty: current.qty + txn.qty,
          sales: current.sales + txn.amount,
        );
      } else {
        productMap[txn.barcode] =
            ReportProduct(
          name: txn.productName,
          barcode: txn.barcode,
          qty: txn.qty,
          sales: txn.amount,
        );
      }

      // --------------------------------------------------------
      // Brand Focus Sales
      // --------------------------------------------------------

      if (focusColumn != null) {
        final product =
            await _productRepository.findByBarcode(
          txn.barcode,
        );

        if (product != null) {
          final dynamic focusValue =
              product[focusColumn];

          final int focus =
              _toInt(focusValue);

          if (focus == 1) {
            brandFocusSales += txn.amount;
          }
        }
      }
    }

    final products =
        productMap.values.toList();

    final totalQty =
        products.fold<int>(
      0,
      (sum, item) =>
          sum + item.qty,
    );

    // ==========================================================
    // INVENTORY
    // ==========================================================

    int inventorySku = 0;
    int inventoryQty = 0;

    double openingInventoryValue = 0;

    final openPeriod =
        await _inventoryRepository.getOpenPeriod(
      storeCode: storeCode,
      userCode: userCode,
    );

    if (openPeriod != null) {
      final details =
          await _inventoryRepository
              .getDetailsByPeriod(
        openPeriod.periodId,
      );

      inventorySku =
          details.length;

      inventoryQty =
          details.fold<int>(
        0,
        (sum, item) =>
            sum +
            (item.openingQty ?? 0),
      );

      // --------------------------------------------------------
      // Opening Inventory Value
      //
      // Opening Value =
      // SUM(Opening Qty × Product Price)
      // --------------------------------------------------------

      for (final item in details) {
        final openingQty =
            item.openingQty ?? 0;

        if (openingQty <= 0) {
          continue;
        }

        final product =
            await _productService
                .findByBarcode(
          item.barcode,
        );

        if (product == null) {
          continue;
        }

        openingInventoryValue +=
            openingQty * product.price;
      }
    }

    // ==========================================================
    // KPI TARGET
    // ==========================================================

    final target =
        await _kpiTargetRepository
            .getCurrentTarget(
      userCode: userCode,
    );

    double monthlyTarget = 0;
    double brandFocusTarget = 0;

    int workingDays = 0;
    int passedDays = 0;

    if (target != null) {
      monthlyTarget =
          _toDouble(
        target['target_sales'],
      );

      brandFocusTarget =
          _toDouble(
        target['target_brand_focus'],
      );

      workingDays =
          _toInt(
        target['working_days'],
      );

      passedDays =
          _toInt(
        target['passed_days'],
      );
    }

    // ==========================================================
    // MTD SALES
    // ==========================================================
    final double mtdSales =
        await _transactionService.getMtdSales(
      userCode: userCode,
      storeCode: storeCode,
    );

    // ==========================================================
    // DEBUG
    // ==========================================================

    print('========================================');
    print('DAILY REPORT');
    print('========================================');
    print('User Code           : $userCode');
    print('Store Code          : $storeCode');
    print('Today Sales         : $totalSales');
    print('MTD Sales           : $mtdSales');
    print('Today Qty           : $totalQty');
    print('Today SKU           : ${products.length}');
    print('Brand Focus Sales   : $brandFocusSales');
    print('Opening Inventory   : $openingInventoryValue');
    print('Monthly Target      : $monthlyTarget');
    print('Brand Focus Target  : $brandFocusTarget');
    print('Working Days        : $workingDays');
    print('Passed Days         : $passedDays');
    print('========================================');

    // ==========================================================
    // REPORT
    // ==========================================================

    return ReportData(
      storeName: 'Cửa hàng của tôi',

      // --------------------------------------------------------
      // Sales
      // --------------------------------------------------------

      totalSku: products.length,
      totalQty: totalQty,
      todaySales: totalSales,
      mtdSales: mtdSales, // 👈 Đã thêm đủ mtdSales bắt buộc

      // --------------------------------------------------------
      // Target
      // --------------------------------------------------------

      monthlyTarget: monthlyTarget,
      // Lưu ý: targetAchievementPercent là getter trong ReportData, 
      // không truyền vào đây để tránh lỗi biên dịch.

      // --------------------------------------------------------
      // Brand Focus
      // --------------------------------------------------------

      brandFocusSales: brandFocusSales,

      // --------------------------------------------------------
      // Inventory
      // --------------------------------------------------------

      inventorySku: inventorySku,
      inventoryQty: inventoryQty,
      openingInventoryValue: openingInventoryValue,

      // --------------------------------------------------------
      // Sync
      // --------------------------------------------------------

      lastSync: DateTime.now(),

      // --------------------------------------------------------
      // Products
      // --------------------------------------------------------

      products: products,
    );
  }

  // ============================================================
  // Convert Dynamic To Double
  // ============================================================

  double _toDouble(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0;
  }

  // ============================================================
  // Convert Dynamic To Int
  // ============================================================

  int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
          value.toString(),
        ) ??
        0;
  }
}