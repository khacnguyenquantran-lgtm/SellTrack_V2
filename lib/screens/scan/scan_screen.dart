/// ------------------------------------------------------------
/// SellTrack
/// File: scan_screen.dart
/// Module: Scan & Sell
/// Purpose: Scan barcode, preview product, and save transaction
/// Database Schema Version: V9
/// Author: OpenAI + Mr Quân
/// ------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:selltrack/models/product.dart';
import 'package:selltrack/services/product_service.dart';
import 'package:selltrack/services/transaction_service.dart';
import 'package:selltrack/widgets/scanner/scan_overlay.dart';

class ScanScreen extends StatefulWidget {
  /// Current logged-in PG/User code.
  ///
  /// Example:
  /// PG233
  final String userCode;

  /// Current selected store code.
  ///
  /// Example:
  /// VNC0268842
  final String storeCode;

  const ScanScreen({
    super.key,
    required this.userCode,
    required this.storeCode,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  // ============================================================
  // SERVICES
  // ============================================================

  final ProductService productService = ProductService.instance;

  final TransactionService transactionService =
      TransactionService.instance;

  // ============================================================
  // SCANNER
  // ============================================================

  final MobileScannerController scannerController =
      MobileScannerController();

  // ============================================================
  // STATE
  // ============================================================

  String barcode = '';

  Product? product;

  int quantity = 1;

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  // ============================================================
  // QUANTITY
  // ============================================================

  void increaseQuantity() {
    setState(() {
      quantity++;
    });
  }

  void decreaseQuantity() {
    if (quantity <= 1) {
      return;
    }

    setState(() {
      quantity--;
    });
  }

  // ============================================================
  // SEARCH PRODUCT
  // ============================================================

  Future<void> searchProduct(String code) async {
    debugPrint('');
    debugPrint('========== searchProduct() ==========');
    debugPrint('Barcode = $code');

    final result = await productService.findByBarcode(code);

    debugPrint('Product = $result');

    if (!mounted) {
      return;
    }

    setState(() {
      barcode = code;
      product = result;
      quantity = 1;
    });

    debugPrint('Current Barcode : $barcode');
    debugPrint('Current Product : ${product?.name}');
  }

  // ============================================================
  // SAVE SCAN
  // ============================================================

  Future<void> saveScan() async {
    if (product == null) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa có sản phẩm để lưu'),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // Stop scanner while saving transaction.
    // ----------------------------------------------------------

    scannerController.stop();

    try {
      // ========================================================
      // SAVE TRANSACTION
      //
      // IMPORTANT:
      // Do NOT use hard-coded ADMIN / STORE001 here.
      //
      // The transaction must belong to the current:
      //   userCode  = widget.userCode
      //   storeCode = widget.storeCode
      //
      // This is required so MTD Sales can reconcile with
      // Daily Report by User + Store.
      // ========================================================

      debugPrint('');
      debugPrint('========== SAVE SALE ==========');
      debugPrint('User Code  : ${widget.userCode}');
      debugPrint('Store Code : ${widget.storeCode}');
      debugPrint('Barcode    : ${product!.barcode}');
      debugPrint('SKU        : ${product!.skuCode}');
      debugPrint('Qty        : $quantity');
      debugPrint(
        'Unit Price : ${product!.price}',
      );
      debugPrint(
        'Amount     : ${product!.price * quantity}',
      );

      await transactionService.saveSale(
        product: product!,
        qty: quantity,
        storeCode: widget.storeCode,
        userCode: widget.userCode,
      );

      if (!mounted) {
        return;
      }

      debugPrint('');
      debugPrint('========== SAVE SUCCESS ==========');
      debugPrint('User Code  : ${widget.userCode}');
      debugPrint('Store Code : ${widget.storeCode}');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã lưu giao dịch thành công',
          ),
        ),
      );

      // ========================================================
      // DEBUG TODAY TRANSACTIONS
      // ========================================================

      final transactions =
          await transactionService.getTodayTransactions(
            userCode: widget.userCode,
            storeCode: widget.storeCode,
            );

      debugPrint('');
      debugPrint('========================================');
      debugPrint('TODAY TRANSACTIONS');
      debugPrint('========================================');
      debugPrint(
        'Total Transactions : ${transactions.length}',
      );

      for (final txn in transactions) {
        debugPrint(
          'TXN: '
          'user=${txn.userCode}, '
          'store=${txn.storeCode}, '
          'barcode=${txn.barcode}, '
          'qty=${txn.qty}, '
          'amount=${txn.amount}',
        );
      }

      debugPrint('========================================');

      // ========================================================
      // RESET SCAN STATE
      // ========================================================

      setState(() {
        barcode = '';
        product = null;
        quantity = 1;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      debugPrint('');
      debugPrint('========== SAVE ERROR ==========');
      debugPrint('Error: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Lỗi lưu dữ liệu: $e',
          ),
        ),
      );
    } finally {
      // --------------------------------------------------------
      // Restart scanner after saving.
      // --------------------------------------------------------

      scannerController.start();
    }
  }

  // ============================================================
  // CANCEL CURRENT SCAN
  // ============================================================

  void cancelScan() {
    setState(() {
      barcode = '';
      product = null;
      quantity = 1;
    });

    scannerController.start();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final total = product == null
        ? 0.0
        : product!.price * quantity;

    final screenHeight =
        MediaQuery.of(context).size.height;

    return Scaffold(
      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        title: const Text(
          'Ghi nhận bán hàng',
        ),
        centerTitle: true,
      ),

      // ========================================================
      // BOTTOM ACTION BAR
      // ========================================================

      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Row(
          children: [
            // ----------------------------------------------------
            // CANCEL
            // ----------------------------------------------------

            SizedBox(
              width: 85,
              height: 56,
              child: ElevatedButton(
                onPressed:
                    product == null ? null : cancelScan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'HỦY',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // ----------------------------------------------------
            // SAVE
            // ----------------------------------------------------

            Expanded(
              child: SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: product == null
                      ? null
                      : () async {
                          await saveScan();
                        },
                  icon: const Icon(
                    Icons.check_circle,
                    size: 20,
                  ),
                  label: const Text(
                    'LƯU GIAO DỊCH',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF2962FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: Column(
        children: [
          // ======================================================
          // SCANNER AREA
          // ======================================================

          AnimatedContainer(
            duration:
                const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            height: product == null
                ? screenHeight * 0.55
                : screenHeight * 0.28,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: scannerController,

                  // ------------------------------------------------
                  // BARCODE DETECTION
                  // ------------------------------------------------

                  onDetect: (capture) async {
                    // Do not scan another product while
                    // current product is being processed.
                    if (product != null) {
                      return;
                    }

                    if (capture.barcodes.isEmpty) {
                      return;
                    }

                    final barcodeData =
                        capture.barcodes.first;

                    final code =
                        barcodeData.rawValue;

                    if (code == null ||
                        code.isEmpty) {
                      return;
                    }

                    await searchProduct(code);
                  },
                ),

                const ScanOverlay(),
              ],
            ),
          ),

          // ======================================================
          // PRODUCT INFORMATION
          // ======================================================

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  // ------------------------------------------------
                  // PRODUCT NAME
                  // ------------------------------------------------

                  Text(
                    product?.name ??
                        'Đưa mã vạch vào khung để bắt đầu',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ------------------------------------------------
                  // PRODUCT CARD
                  // ------------------------------------------------

                  if (product != null)
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _infoRow(
                              'Barcode',
                              product!.barcode,
                            ),
                            _infoRow(
                              'SKU',
                              product!.skuCode,
                            ),
                            _infoRow(
                              'Brand',
                              product!.brand,
                            ),
                            _infoRow(
                              'Category',
                              product!.category,
                            ),
                            _infoRow(
                              'Price',
                              '${product!.price.toStringAsFixed(0)} đ',
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  // ------------------------------------------------
                  // QUANTITY TITLE
                  // ------------------------------------------------

                  const Text(
                    'SỐ LƯỢNG',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5B4BDB),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ------------------------------------------------
                  // QUANTITY CONTROL
                  // ------------------------------------------------

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed:
                            decreaseQuantity,
                        icon: const Icon(
                          Icons.remove_circle,
                        ),
                        color: Colors.red,
                        iconSize: 42,
                      ),

                      const SizedBox(width: 24),

                      Text(
                        quantity.toString(),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(width: 24),

                      IconButton(
                        onPressed:
                            increaseQuantity,
                        icon: const Icon(
                          Icons.add_circle,
                        ),
                        color:
                            const Color(0xFF5B4BDB),
                        iconSize: 42,
                      ),
                    ],
                  ),

                  const SizedBox(height: 9),

                  // ------------------------------------------------
                  // TOTAL AMOUNT
                  // ------------------------------------------------

                  if (product != null)
                    Card(
                      color: const Color(
                        0xFF5B4BDB,
                      ).withValues(alpha: 0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,
                          children: [
                            const Text(
                              'Thành tiền',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${total.toStringAsFixed(0)} đ',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight:
                                    FontWeight.bold,
                                color:
                                    Color(0xFF5B4BDB),
                              ),
                            ),
                          ],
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

  // ============================================================
  // INFO ROW
  // ============================================================

  Widget _infoRow(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}