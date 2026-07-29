import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:selltrack/models/product.dart';
import 'package:selltrack/models/scan_record.dart';
import 'package:selltrack/services/product_service.dart';
import 'package:selltrack/services/scan_service.dart';
import 'package:selltrack/widgets/scanner/scan_overlay.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ProductService productService = ProductService();
  final ScanService scanService = ScanService();

  final MobileScannerController scannerController =
      MobileScannerController();

  String barcode = "";
  Product? product;
  int quantity = 1;

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  void increaseQuantity() {
    setState(() {
      quantity++;
    });
  }

  void decreaseQuantity() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  void searchProduct(String code) {
    final result = productService.findByBarcode(code);

    setState(() {
      barcode = code;
      product = result;
      quantity = 1;
    });
  }

  void saveScan() {
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Chưa có sản phẩm để lưu"),
        ),
      );
      return;
    }

    scannerController.stop();

    final record = ScanRecord(
      storeCode: "STORE001",
      barcode: barcode,
      productName: product!.name,
      quantity: quantity,
      scanTime: DateTime.now(),
    );

    scanService.save(record);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Đã lưu thành công"),
      ),
    );

    setState(() {
      barcode = "";
      product = null;
      quantity = 1;
    });

    scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ghi nhận bán hàng"),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                MobileScanner(
                  controller: scannerController,
                  onDetect: (capture) {
                    final code = capture.barcodes.first.rawValue;

                    if (code != null && code != barcode) {
                      searchProduct(code);
                    }
                  },
                ),
                const ScanOverlay(),
              ],
            ),
          ),

          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    product == null
                        ? "Đưa mã vạch vào khung để bắt đầu"
                        : product!.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (barcode.isNotEmpty)
                    Text(
                      "Barcode: $barcode",
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),

                  const SizedBox(height: 20),

                  const Text(
                    "SỐ LƯỢNG",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: decreaseQuantity,
                        icon: const Icon(Icons.remove_circle),
                        iconSize: 42,
                        color: Colors.red,
                      ),

                      const SizedBox(width: 20),

                      Text(
                        quantity.toString(),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(width: 20),

                      IconButton(
                        onPressed: increaseQuantity,
                        icon: const Icon(Icons.add_circle),
                        iconSize: 42,
                        color: Colors.green,
                      ),
                    ],
                  ),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: saveScan,
                      icon: const Icon(Icons.check_circle),
                      label: const Text(
                        "LƯU",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Center(
                    child: Text(
                      "Đã lưu: ${scanService.totalRecords()} bản ghi",
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}