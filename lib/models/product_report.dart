class ProductReport {
  final String productName;
  final String barcode;
  final int quantity;
  final double sales;

  const ProductReport({
    required this.productName,
    required this.barcode,
    required this.quantity,
    required this.sales,
  });

  ProductReport copyWith({
    String? productName,
    String? barcode,
    int? quantity,
    double? sales,
  }) {
    return ProductReport(
      productName: productName ?? this.productName,
      barcode: barcode ?? this.barcode,
      quantity: quantity ?? this.quantity,
      sales: sales ?? this.sales,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'barcode': barcode,
      'quantity': quantity,
      'sales': sales,
    };
  }

  factory ProductReport.fromMap(Map<String, dynamic> map) {
    return ProductReport(
      productName: map['productName'] ?? '',
      barcode: map['barcode'] ?? '',
      quantity: map['quantity'] ?? 0,
      sales: (map['sales'] ?? 0).toDouble(),
    );
  }
}