enum ScanMode {
  sales,
  inventory,
}

class ScanController {
  final ScanMode mode;

  ScanController(this.mode);

  Future<void> onBarcodeScanned(String barcode) async {
    switch (mode) {
      case ScanMode.sales:
        await _saveSales(barcode);
        break;

      case ScanMode.inventory:
        await _saveInventory(barcode);
        break;
    }
  }

  Future<void> _saveSales(String barcode) async {}

  Future<void> _saveInventory(String barcode) async {}
}