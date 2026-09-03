/// ------------------------------------------------------------
/// SellTrack
/// File: report_product.dart
/// Module: Report
/// Purpose: Product item for Daily Report
/// ------------------------------------------------------------

class ReportProduct {
  final String name;
  final String barcode;
  final int qty;
  final double sales;

  const ReportProduct({
    required this.name,
    required this.barcode,
    required this.qty,
    required this.sales,
  });
}