/// ------------------------------------------------------------
/// SellTrack V5
/// File: inventory_scan_screen.dart
/// Module: Inventory
/// Purpose: Inventory Count Screen
///
/// Database Schema Version : V6
/// Inventory Engine        : ADR-001
///
/// Inventory modes:
///   1. Kiểm tồn đầu tháng  -> opening_qty
///   2. Kiểm tồn thực tế    -> closing_qty
///
/// IMPORTANT:
/// - Opening inventory and actual inventory are separated.
/// - Opening inventory must not be changed by actual inventory scans.
/// - Closing inventory is the latest actual scanned inventory.
/// ------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'inventory_excel_export_service.dart';

import 'package:selltrack/models/product.dart';
import '../services/product_service.dart';

import 'inventory_repository.dart';
import 'scanner_view.dart';
import 'product_card.dart';
import 'quantity_panel.dart';
import 'action_buttons.dart';
import 'goods_received_service.dart';

enum InventoryCountMode {
  opening,
  received,
  closing,
}

class InventoryScanScreen extends StatefulWidget {
  const InventoryScanScreen({
    super.key,
    required this.userCode,
    required this.storeCode,
  });

  final String userCode;
  final String storeCode;

  @override
  State<InventoryScanScreen> createState() =>
      _InventoryScanScreenState();
}

class _InventoryScanScreenState
    extends State<InventoryScanScreen> {
  final MobileScannerController scannerController =
      MobileScannerController();

  final TextEditingController priceController =
      TextEditingController();

  final TextEditingController quantityController =
      TextEditingController(text: '1');

  Product? product;

  String? scannedBarcode;

  int quantity = 1;

  bool isLoading = false;
  bool isProcessing = false;
  bool isSaving = false;

  InventoryCountMode? mode;

  // ============================================================
  // Dispose
  // ============================================================

  @override
  void dispose() {
    scannerController.dispose();
    priceController.dispose();
    quantityController.dispose();

    super.dispose();
  }

  // ============================================================
  // Mode
  // ============================================================

  String get modeTitle {
    switch (mode) {
      case InventoryCountMode.opening:
        return 'KIỂM TỒN ĐẦU THÁNG';

      case InventoryCountMode.received:
        return 'NHẬP HÀNG';

      case InventoryCountMode.closing:
        return 'KIỂM TỒN CUỐI THÁNG';

      case null:
        return 'KIỂM TỒN';
    }
  }

  String get modeDescription {
    switch (mode) {
      case InventoryCountMode.opening:
        return 'Tồn đầu kỳ - chỉ kiểm một lần';

      case InventoryCountMode.received:
        return 'Scan hàng nhập. Mỗi lần nhập được lưu riêng theo ngày.';

      case InventoryCountMode.closing:
        return 'Scan tồn cuối tháng thực tế';

      case null:
        return '';
    }
  }

  // ============================================================
  // Quantity
  // ============================================================

  void increaseQuantity() {
    if (isSaving) return;

    setState(() {
      quantity++;
      quantityController.text = quantity.toString();
      quantityController.selection =
          TextSelection.collapsed(
        offset: quantityController.text.length,
      );
    });
  }

  void decreaseQuantity() {
    if (isSaving) return;

    if (quantity <= 0) {
      return;
    }

    setState(() {
      quantity--;

      quantityController.text =
          quantity.toString();

      quantityController.selection =
          TextSelection.collapsed(
        offset: quantityController.text.length,
      );
    });
  }

  void setQuantityFromText(String value) {
    final parsed = int.tryParse(value);

    if (parsed == null || parsed < 0) {
      return;
    }

    setState(() {
      quantity = parsed;
    });
  }

  // ============================================================
  // Barcode Detected
  // ============================================================

  Future<void> onBarcodeDetected(
    String barcode,
  ) async {
    if (mode == null) {
      return;
    }

    if (isProcessing || isSaving) {
      return;
    }

    isProcessing = true;

    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      final cleanBarcode = barcode.trim();

      if (cleanBarcode.isEmpty) {
        return;
      }

      debugPrint('');
      debugPrint(
        '========================================',
      );
      debugPrint('INVENTORY SCAN');
      debugPrint('Mode    : $modeTitle');
      debugPrint('Barcode : $cleanBarcode');
      debugPrint(
        '========================================',
      );

      final p =
          await ProductService.instance.findByBarcode(
        cleanBarcode,
      );

      if (!mounted) {
        return;
      }

      // --------------------------------------------------------
      // Product Not Found
      // --------------------------------------------------------

      if (p == null) {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không tìm thấy sản phẩm tương ứng',
            ),
            backgroundColor: Colors.red,
            duration: Duration(milliseconds: 1200),
          ),
        );

        return;
      }

      // --------------------------------------------------------
      // Stop Camera
      // --------------------------------------------------------

      await scannerController.stop();

      // --------------------------------------------------------
      // Display Product
      // --------------------------------------------------------

      setState(() {
        scannedBarcode = cleanBarcode;

        product = p;

        quantity = 1;
        quantityController.text = '1';

        priceController.text =
            p.price.toStringAsFixed(0);

        isLoading = false;
      });

      debugPrint('Product Found');
      debugPrint('SKU  : ${p.skuCode}');
      debugPrint('Name : ${p.name}');
      debugPrint('Price: ${p.price}');
    } catch (e, stackTrace) {
      debugPrint(
        'InventoryScanScreen scan error: $e',
      );

      debugPrint(
        stackTrace.toString(),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Lỗi khi quét sản phẩm: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      isProcessing = false;
    }
  }

  // ============================================================
  // Save Inventory
  // ============================================================

  Future<void> saveInventory() async {
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Vui lòng quét sản phẩm trước khi lưu',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    if (mode == null) {
      return;
    }

    if (isSaving) {
      return;
    }

    // Make sure latest typed quantity is used.
    final parsedQuantity =
        int.tryParse(
          quantityController.text.trim(),
        );

    if (parsedQuantity == null ||
        parsedQuantity < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Số lượng không hợp lệ',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    setState(() {
      quantity = parsedQuantity;
      isSaving = true;
    });

    try {
      final currentProduct = product!;
      final now = DateTime.now();

      final periodId =
          await InventoryRepository.instance
              .getOrCreateOpenPeriod(
        storeCode: widget.storeCode,
        userCode: widget.userCode,
      );

      // ========================================================
      // OPENING INVENTORY
      // ========================================================

      if (mode == InventoryCountMode.opening) {
        final existing =
            await InventoryRepository.instance
                .getDetailByBarcode(
          periodId: periodId,
          barcode: currentProduct.barcode,
        );

        // Opening inventory is intentionally protected.
        // Once opening_qty exists, do not overwrite it.
        if (existing?.openingQty != null) {
          if (!mounted) return;

          setState(() {
            isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'SKU này đã có tồn đầu tháng. '
                'Muốn kiểm lại hãy dùng "Kiểm tồn thực tế".',
              ),
              backgroundColor: Colors.orange,
              duration: Duration(milliseconds: 1800),
            ),
          );

          return;
        }

        debugPrint('');
        debugPrint(
          '========================================',
        );
        debugPrint('SAVE OPENING INVENTORY');
        debugPrint(
          'Store       : ${widget.storeCode}',
        );
        debugPrint(
          'User        : ${widget.userCode}',
        );
        debugPrint(
          'Barcode     : ${currentProduct.barcode}',
        );
        debugPrint(
          'SKU         : ${currentProduct.skuCode}',
        );
        debugPrint(
          'Opening Qty : $quantity',
        );
        debugPrint(
          '========================================',
        );

        await InventoryRepository.instance
            .saveOpening(
          periodId: periodId,
          barcode: currentProduct.barcode,
          skuCode: currentProduct.skuCode,
          productName: currentProduct.name,
          openingQty: quantity,
          scanTime: now,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Đã lưu tồn đầu tháng',
            ),
            backgroundColor: Colors.green,
            duration: Duration(milliseconds: 1000),
          ),
        );
      }

      // ========================================================
      // GOODS RECEIVED / NHẬP HÀNG
      // ========================================================

      else if (mode == InventoryCountMode.received) {
        final importBatchId =
            'GR_${widget.storeCode}_${widget.userCode}_${now.microsecondsSinceEpoch}';

        // 1. Lưu lịch sử từng lần nhập hàng.
        await GoodsReceivedService.instance.saveGoodsReceived(
          periodId: periodId,
          importBatchId: importBatchId,
          barcode: currentProduct.barcode,
          skuCode: currentProduct.skuCode,
          productName: currentProduct.name,
          receivedQty: quantity,
          unitPrice: currentProduct.price,
          receivedAt: now,
        );

        // 2. Cập nhật inventory period.
        //
        // saveReceived() sẽ:
        // - tạo inventory detail nếu SKU chưa tồn tại;
        // - cộng dồn received_qty nếu SKU đã tồn tại;
        // - đánh dấu period cần sync Firebase.
        await InventoryRepository.instance.saveReceived(
          periodId: periodId,
          barcode: currentProduct.barcode,
          skuCode: currentProduct.skuCode,
          productName: currentProduct.name,
          receivedQty: quantity,
          scanTime: now,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã lưu nhập hàng'),
            backgroundColor: Colors.green,
            duration: Duration(milliseconds: 1000),
          ),
        );
      }

      // ========================================================
      // CLOSING / ACTUAL INVENTORY
      // ========================================================

      else {
        debugPrint('');
        debugPrint(
          '========================================',
        );
        debugPrint('SAVE ACTUAL INVENTORY');
        debugPrint(
          'Store       : ${widget.storeCode}',
        );
        debugPrint(
          'User        : ${widget.userCode}',
        );
        debugPrint(
          'Barcode     : ${currentProduct.barcode}',
        );
        debugPrint(
          'SKU         : ${currentProduct.skuCode}',
        );
        debugPrint(
          'Closing Qty : $quantity',
        );
        debugPrint(
          '========================================',
        );

        await InventoryRepository.instance
            .saveClosing(
          periodId: periodId,
          barcode: currentProduct.barcode,
          skuCode: currentProduct.skuCode,
          productName: currentProduct.name,
          closingQty: quantity,
          scanTime: now,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Đã lưu tồn cuối tháng',
            ),
            backgroundColor: Colors.green,
            duration: Duration(milliseconds: 1000),
          ),
        );
      }

      resetScreen();
    } catch (e, stackTrace) {
      debugPrint('');
      debugPrint(
        '========================================',
      );
      debugPrint('INVENTORY SAVE ERROR');
      debugPrint('$e');
      debugPrint(
        '========================================',
      );

      debugPrint(
        stackTrace.toString(),
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Lỗi khi lưu kiểm tồn: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // EXPORT EXCEL
  // ============================================================

  Future<void> _exportExcel() async {
    if (isSaving) return;

    try {
      // IMPORTANT:
      // Do NOT create a new inventory period just for exporting.
      // Only export data from the current OPEN period.
      final period =
          await InventoryRepository.instance.getOpenPeriod(
        storeCode: widget.storeCode,
        userCode: widget.userCode,
      );

      if (period == null) {
        if (!mounted) return;
        await _showExportMessage(
          title: 'Chưa có dữ liệu xuất',
          message:
              'Chưa có dữ liệu kiểm tồn để xuất Excel.',
        );
        return;
      }

      final details =
          await InventoryRepository.instance.getDetailsByPeriod(
        period.periodId,
      );

      final receivedRows =
          await GoodsReceivedService.instance.getByPeriod(
        periodId: period.periodId,
      );

      // At least one of the 3 inventory data sources must contain data.
      final hasInventoryData = details.isNotEmpty;
      final hasReceivedData = receivedRows.isNotEmpty;

      if (!hasInventoryData && !hasReceivedData) {
        if (!mounted) return;
        await _showExportMessage(
          title: 'Chưa có dữ liệu xuất',
          message:
              'Chưa có dữ liệu kiểm tồn hoặc nhập hàng để xuất Excel.',
        );
        return;
      }

      // ------------------------------------------------------------
      // Merge received rows by barcode so the Excel contains one
      // inventory row per SKU and keeps the latest received date.
      // ------------------------------------------------------------
      final Map<String, DateTime> receivedAtByBarcode = {};

      for (final row in receivedRows) {
        final barcode =
            row['barcode']?.toString().trim() ?? '';

        if (barcode.isEmpty) continue;

        final rawDate =
            row['received_at'] ??
            row['receivedAt'] ??
            row['created_at'] ??
            row['createdAt'];

        DateTime? date;

        if (rawDate is DateTime) {
          date = rawDate;
        } else if (rawDate != null) {
          date = DateTime.tryParse(rawDate.toString());
        }

        if (date == null) continue;

        final oldDate = receivedAtByBarcode[barcode];

        if (oldDate == null || date.isAfter(oldDate)) {
          receivedAtByBarcode[barcode] = date;
        }
      }

      final List<Map<String, dynamic>> items = [];

      for (final detail in details) {
        final product =
            await ProductService.instance.findByBarcode(
          detail.barcode,
        );

        final receivedAt =
            receivedAtByBarcode[detail.barcode];

        items.add({
          'barcode': detail.barcode,
          'sku': detail.skuCode ?? product?.skuCode ?? '',
          'name':
              detail.productName ?? product?.name ?? '',
          'brand': product?.brand ?? '',
          'category': product?.category ?? '',
          'unitPrice': product?.price ?? 0,
          'openingQty': detail.openingQty ?? 0,
          'receivedQty': detail.receivedQty,
          'closingQty': detail.closingQty,
          'receivedAt': receivedAt,
        });
      }

      // In case GR exists but there is no corresponding inventory detail,
      // add those rows as well so exported data is not lost.
      final existingBarcodes =
          items.map((e) => e['barcode']?.toString()).toSet();

      for (final row in receivedRows) {
        final barcode =
            row['barcode']?.toString().trim() ?? '';

        if (barcode.isEmpty || existingBarcodes.contains(barcode)) {
          continue;
        }

        final product =
            await ProductService.instance.findByBarcode(barcode);

        final rawQty =
            row['received_qty'] ??
            row['receivedQty'] ??
            row['qty'] ??
            0;

        final receivedQty = rawQty is num
            ? rawQty.toInt()
            : int.tryParse(rawQty.toString()) ?? 0;

        items.add({
          'barcode': barcode,
          'sku': row['sku_code']?.toString() ??
              row['skuCode']?.toString() ??
              product?.skuCode ??
              '',
          'name': row['product_name']?.toString() ??
              row['productName']?.toString() ??
              product?.name ??
              '',
          'brand': product?.brand ?? '',
          'category': product?.category ?? '',
          'unitPrice': product?.price ??
              (row['unit_price'] is num
                  ? row['unit_price']
                  : 0),
          'openingQty': 0,
          'receivedQty': receivedQty,
          'closingQty': null,
          'receivedAt': receivedAtByBarcode[barcode],
        });

        existingBarcodes.add(barcode);
      }

      if (items.isEmpty) {
        if (!mounted) return;
        await _showExportMessage(
          title: 'Chưa có dữ liệu xuất',
          message:
              'Không có dữ liệu hợp lệ để tạo file Excel.',
        );
        return;
      }

      await InventoryExcelExportService.exportInventory(
        periodId: period.periodId,
        items: items,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xuất Excel kiểm tồn'),
          backgroundColor: Colors.green,
          duration: Duration(milliseconds: 1400),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('INVENTORY EXPORT ERROR: $e');
      debugPrint(stackTrace.toString());

      if (!mounted) return;

      await _showExportMessage(
        title: 'Xuất Excel thất bại',
        message: 'Không thể xuất file Excel.\n$e',
      );
    }
  }

  Future<void> _showExportMessage({
    required String title,
    required String message,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ĐÓNG'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // Reset
  // ============================================================

  Future<void> resetScreen() async {
    if (!mounted) {
      return;
    }

    setState(() {
      scannedBarcode = null;

      product = null;

      quantity = 1;

      quantityController.text = '1';

      priceController.clear();

      isLoading = false;

      isSaving = false;
    });

    try {
      await scannerController.start();
    } catch (e) {
      debugPrint(
        'Camera restart error: $e',
      );
    }
  }

  // ============================================================
  // Change Mode
  // ============================================================

  Future<void> changeMode() async {
    await scannerController.stop();

    if (!mounted) return;

    setState(() {
      mode = null;
      product = null;
      scannedBarcode = null;
      quantity = 1;
      quantityController.text = '1';
      priceController.clear();
      isLoading = false;
    });
  }

  // ============================================================
  // Mode Selector
  // ============================================================

  Widget _buildModeSelector() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiểm tồn'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Thêm',
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'export_excel') {
                _exportExcel();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'export_excel',
                child: Row(
                  children: [
                    Icon(Icons.file_download_outlined),
                    SizedBox(width: 10),
                    Text('Export Excel'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              const Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Color(0xffF57C00),
              ),

              const SizedBox(height: 18),

              const Text(
                'CHỌN LOẠI KIỂM TỒN',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 28),

              _buildModeCard(
                icon: Icons.inventory_2_outlined,
                title: 'KIỂM TỒN ĐẦU THÁNG',
                description:
                    'Scan tồn đầu kỳ. '
                    'Tồn đầu sau khi ghi nhận sẽ được giữ nguyên.',
                color: Colors.blue,
                onTap: () {
                  setState(() {
                    mode =
                        InventoryCountMode.opening;
                  });
                },
              ),

              const SizedBox(height: 16),

              _buildModeCard(
                icon: Icons.local_shipping_outlined,
                title: 'NHẬP HÀNG',
                description:
                    'Scan hàng nhập và nhập số lượng. '
                    'Mỗi lần nhập được lưu theo ngày.',
                color: Colors.green,
                onTap: () {
                  setState(() {
                    mode =
                        InventoryCountMode.received;
                  });
                },
              ),

              const SizedBox(height: 16),

              _buildModeCard(
                icon: Icons.fact_check_outlined,
                title: 'KIỂM TỒN CUỐI THÁNG',
                description:
                    'Scan tồn cuối tháng thực tế. '
                    'Kết quả mới sẽ cập nhật closing_qty.',
                color: Colors.orange,
                onTap: () {
                  setState(() {
                    mode =
                        InventoryCountMode.closing;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color:
                      color.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: color,
                        fontSize: 15,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade500,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Scan Screen
  // ============================================================

  Widget _buildScanScreen() {
    final screenHeight =
        MediaQuery.of(context).size.height;

    final double cameraHeight =
        product == null
            ? screenHeight * 0.40
            : 150.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(modeTitle),
        centerTitle: true,
        toolbarHeight: 48,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: isSaving
              ? null
              : changeMode,
        ),
      ),
      body: Column(
        children: [
          // ======================================================
          // Mode Banner
          // ======================================================

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            color: mode ==
                    InventoryCountMode.opening
                ? Colors.blue.shade50
                : mode == InventoryCountMode.received
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
            child: Row(
              children: [
                Icon(
                  mode ==
                          InventoryCountMode.opening
                      ? Icons.inventory_2_outlined
                      : mode == InventoryCountMode.received
                          ? Icons.local_shipping_outlined
                          : Icons.fact_check_outlined,
                  size: 20,
                  color: mode ==
                          InventoryCountMode.opening
                      ? Colors.blue
                      : mode == InventoryCountMode.received
                          ? Colors.green
                          : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    modeDescription,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ======================================================
          // Scanner
          // ======================================================

          AnimatedContainer(
            duration:
                const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            height: cameraHeight,
            child: ScannerView(
              controller: scannerController,
              onBarcodeDetected:
                  onBarcodeDetected,
            ),
          ),

          // ======================================================
          // Content
          // ======================================================

          Expanded(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  ProductCard(
                    product: product,
                  ),

                  const SizedBox(height: 8),

                  QuantityPanel(
                    quantity: quantity,
                    quantityController:
                        quantityController,
                    priceController:
                        priceController,
                    onQuantityChanged:
                        setQuantityFromText,
                    onIncrease:
                        increaseQuantity,
                    onDecrease:
                        decreaseQuantity,
                  ),

                  const SizedBox(height: 8),

                  ActionButtons(
                    onSave: isSaving
                        ? () {}
                        : saveInventory,
                    onCancel: isSaving
                        ? () {}
                        : resetScreen,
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
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (mode == null) {
      return _buildModeSelector();
    }

    return _buildScanScreen();
  }
}