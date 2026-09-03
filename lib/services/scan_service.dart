import '../models/scan_record.dart';
import '../screens/report/report_data.dart';
import '../screens/report/report_product.dart';

class ScanService {
  ScanService._();

  static final ScanService instance = ScanService._();

  factory ScanService() => instance;

  final List<ScanRecord> _records = [];

  void save(ScanRecord record) {
    _records.add(record);
  }

  List<ScanRecord> getAll() {
    return List.unmodifiable(_records);
  }

  int totalRecords() {
    return _records.length;
  }

  void clear() {
    _records.clear();
  }

  ReportData getTodayReport() {
    final Map<String, ReportProduct> productMap = {};

    for (final record in _records) {
      if (productMap.containsKey(record.barcode)) {
        final current = productMap[record.barcode]!;

        productMap[record.barcode] = ReportProduct(
          name: current.name,
          barcode: current.barcode,
          qty: current.qty + record.quantity,
          sales: 0,
        );
      } else {
        productMap[record.barcode] = ReportProduct(
          name: record.productName,
          barcode: record.barcode,
          qty: record.quantity,
          sales: 0,
        );
      }
    }

    final products = productMap.values.toList();

    final totalQty = products.fold(
      0,
      (sum, item) => sum + item.qty,
    );

    return ReportData(
      totalSku: products.length,
      totalQty: totalQty,
      todaySales: 0,
      mtdSales: 0,
      monthlyTarget: 0,
      lastSync: DateTime.now(),
      products: products,
    );
  }
}