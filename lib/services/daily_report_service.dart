/// ------------------------------------------------------------
/// SellTrack
/// File: daily_report_service.dart
/// Module: Service
/// Purpose: Daily Report Business Logic
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import '../models/daily_report_model.dart';
import '../models/product_summary_model.dart';
import '../models/transaction_model.dart';
import '../repositories/product_repository.dart';
import '../repositories/transaction_repository.dart';

class DailyReportService {
  DailyReportService({
    required TransactionRepository transactionRepository,
    required ProductRepository productRepository,
  })  : _transactionRepository = transactionRepository,
        _productRepository = productRepository;

  final TransactionRepository _transactionRepository;
  final ProductRepository _productRepository;

  // ============================================================
  // Generate Daily Report
  // ============================================================

  Future<DailyReportModel> generateDailyReport({
    required String storeCode,
    required String storeName,
    required DateTime reportDate,
  }) async {
    final todayTransactions = await _transactionRepository.getByDate(
      storeCode: storeCode,
      reportDate: reportDate,
    );

    final monthTransactions = await _transactionRepository.getByMonth(
      storeCode: storeCode,
      reportDate: reportDate,
    );

    final products = await _productRepository.getAll();

    final productSummary = _buildProductSummary(todayTransactions);

    final totalQty = _calculateTotalQty(todayTransactions);

    final totalSales = _calculateTotalSales(todayTransactions);

    final totalCategory = _calculateTotalCategory(todayTransactions);

    final skuCoverage = _calculateSkuCoverage(monthTransactions);

    return DailyReportModel(
      storeCode: storeCode,
      storeName: storeName,
      reportDate: reportDate,
      totalQty: totalQty,
      totalCategory: totalCategory,
      totalSales: totalSales,
      skuCoverage: skuCoverage,
      totalSku: products.length,
      isSubmitted: false,
      syncStatus: 'Pending',
      products: productSummary,
    );
  }

  // ============================================================
  // Calculate Total Qty
  // ============================================================

  int _calculateTotalQty(List<TransactionModel> transactions) {
    return transactions.fold(
      0,
      (sum, item) => sum + item.qty,
    );
  }

  // ============================================================
  // Calculate Total Sales
  // ============================================================

  double _calculateTotalSales(List<TransactionModel> transactions) {
    return transactions.fold(
      0,
      (sum, item) => sum + item.amount,
    );
  }

  // ============================================================
  // Calculate Category
  // ============================================================

  int _calculateTotalCategory(List<TransactionModel> transactions) {
    return transactions
        .map((e) => e.category)
        .whereType<String>()
        .toSet()
        .length;
  }

  // ============================================================
  // Calculate SKU Coverage
  // ============================================================

  int _calculateSkuCoverage(List<TransactionModel> transactions) {
    return transactions
        .map((e) => e.skuCode)
        .toSet()
        .length;
  }

  // ============================================================
  // Build Product Summary
  // ============================================================

  List<ProductSummaryModel> _buildProductSummary(
    List<TransactionModel> transactions,
  ) {
    final Map<String, ProductSummaryModel> summary = {};

    for (final item in transactions) {
      if (summary.containsKey(item.skuCode)) {
        final current = summary[item.skuCode]!;

        summary[item.skuCode] = current.copyWith(
          qty: current.qty + item.qty,
          sales: current.sales + item.amount,
        );
      } else {
        summary[item.skuCode] = ProductSummaryModel(
          productCode: item.skuCode,
          productName: item.productName,
          category: item.category ?? '',
          qty: item.qty,
          sales: item.amount,
        );
      }
    }

    final result = summary.values.toList();

    result.sort(
      (a, b) => a.productName.compareTo(b.productName),
    );

    return result;
  }
}