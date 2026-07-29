import 'product_report.dart';

class DailyReport {
  final String storeName;
  final String pgName;
  final DateTime reportDate;

  // Sales
  final double todaySales;
  final double mtdSales;
  final double monthlyTarget;

  // Daily Summary
  final int sku;
  final int quantity;

  // Product List
  final List<ProductReport> products;

  const DailyReport({
    required this.storeName,
    required this.pgName,
    required this.reportDate,
    required this.todaySales,
    required this.mtdSales,
    required this.monthlyTarget,
    required this.sku,
    required this.quantity,
    required this.products,
  });

  double get achievement {
    if (monthlyTarget <= 0) return 0;
    return (mtdSales / monthlyTarget) * 100;
  }
}