class ScanRecord {
  final String storeCode;
  final String barcode;
  final String productName;
  final int quantity;
  final DateTime scanTime;

  const ScanRecord({
    required this.storeCode,
    required this.barcode,
    required this.productName,
    required this.quantity,
    required this.scanTime,
  });
}