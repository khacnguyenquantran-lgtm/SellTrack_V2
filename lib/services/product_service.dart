import '../database/product_master.dart';
import '../models/product.dart';

class ProductService {
  Product? findByBarcode(String barcode) {
    try {
      return productMaster.firstWhere(
        (item) => item.barcode == barcode,
      );
    } catch (_) {
      return null;
    }
  }
}