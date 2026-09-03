/// ------------------------------------------------------------
/// SellTrack
/// File: product_summary_model.dart
/// Module: Model
/// Purpose: Daily Report Product Summary
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

class ProductSummaryModel {
  final String productCode;
  final String productName;
  final String category;

  final int qty;
  final double sales;

  const ProductSummaryModel({
    required this.productCode,
    required this.productName,
    required this.category,
    required this.qty,
    required this.sales,
  });

  ProductSummaryModel copyWith({
    String? productCode,
    String? productName,
    String? category,
    int? qty,
    double? sales,
  }) {
    return ProductSummaryModel(
      productCode: productCode ?? this.productCode,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      qty: qty ?? this.qty,
      sales: sales ?? this.sales,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductSummaryModel &&
          other.productCode == productCode;

  @override
  int get hashCode => productCode.hashCode;
}