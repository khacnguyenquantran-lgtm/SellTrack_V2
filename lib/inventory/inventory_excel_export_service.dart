import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;

class InventoryExcelExportService {
  /// Export inventory data ra Excel.
  ///
  /// Mỗi item có thể chứa:
  /// barcode, name, sku, brand, category, unitPrice,
  /// openingQty, receivedQty, closingQty,
  /// receivedAt.
  static Future<void> exportInventory({
    required String periodId,
    required List<Map<String, dynamic>> items,
  }) async {
    final workbook = xlsio.Workbook();
    final sheet = workbook.worksheets[0];

    sheet.name = 'Inventory';

    // =========================
    // TITLE
    // =========================
    final title = sheet.getRangeByName('A1:J1');
    title.merge();
    title.setText('MT SellTrack - INVENTORY');
    title.cellStyle.bold = true;
    title.cellStyle.fontSize = 16;

    // =========================
    // PERIOD
    // =========================
    final period = sheet.getRangeByName('A2:J2');
    period.merge();
    period.setText('Inventory Period: $periodId');

    // =========================
    // HEADER
    // =========================
    final headers = <String>[
      'Barcode',
      'Tên hàng',
      'SKU',
      'Brand',
      'Category',
      'Đơn giá',
      'Tồn đầu tháng',
      'Nhập hàng',
      'Tồn cuối tháng',
      'Ngày nhập',
    ];

    for (var i = 0; i < headers.length; i++) {
      final cell = sheet.getRangeByIndex(4, i + 1);

      cell.setText(headers[i]);

      cell.cellStyle.bold = true;
      cell.cellStyle.fontSize = 11;
      cell.cellStyle.hAlign = xlsio.HAlignType.center;
      cell.cellStyle.vAlign = xlsio.VAlignType.center;
    }

    // =========================
    // DATA
    // =========================
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final row = i + 5;

      sheet.getRangeByIndex(row, 1).setText(
        '${item['barcode'] ?? ''}',
      );

      sheet.getRangeByIndex(row, 2).setText(
        '${item['name'] ?? ''}',
      );

      sheet.getRangeByIndex(row, 3).setText(
        '${item['sku'] ?? ''}',
      );

      sheet.getRangeByIndex(row, 4).setText(
        '${item['brand'] ?? ''}',
      );

      sheet.getRangeByIndex(row, 5).setText(
        '${item['category'] ?? ''}',
      );

      sheet.getRangeByIndex(row, 6).setNumber(
        _toDouble(item['unitPrice']),
      );

      sheet.getRangeByIndex(row, 7).setNumber(
        _toDouble(item['openingQty']),
      );

      sheet.getRangeByIndex(row, 8).setNumber(
        _toDouble(item['receivedQty']),
      );

      sheet.getRangeByIndex(row, 9).setNumber(
        _toDouble(item['closingQty']),
      );

      sheet.getRangeByIndex(row, 10).setText(
        '${item['receivedAt'] ?? ''}',
      );
    }

    // =========================
    // FORMAT (Đã sửa lỗi items rỗng)
    // =========================
    if (items.isNotEmpty) {
      final lastRow = items.length + 4;

      if (lastRow >= 5) {
        sheet.getRangeByName('F5:F$lastRow')
            .numberFormat = '#,##0';

        sheet.getRangeByName('G5:I$lastRow')
            .numberFormat = '#,##0';
      }
    }

    // =========================
    // COLUMN WIDTH
    // =========================
    sheet.getRangeByName('A1:A1000').columnWidth = 18;
    sheet.getRangeByName('B1:B1000').columnWidth = 38;
    sheet.getRangeByName('C1:C1000').columnWidth = 14;
    sheet.getRangeByName('D1:D1000').columnWidth = 18;
    sheet.getRangeByName('E1:E1000').columnWidth = 18;
    sheet.getRangeByName('F1:F1000').columnWidth = 15;
    sheet.getRangeByName('G1:I1000').columnWidth = 16;
    sheet.getRangeByName('J1:J1000').columnWidth = 22;

    // =========================
    // FREEZE HEADER
    // =========================
    sheet.getRangeByName('A5').freezePanes();

    // =========================
    // SAVE & SHARE
    // =========================
    final List<int> bytes = workbook.saveAsStream();

    workbook.dispose();

    final fileName =
        'MT_SellTrack_Inventory_$periodId.xlsx';

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(bytes),
            mimeType:
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        fileNameOverrides: [fileName],
        subject: fileName,
      ),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString().replaceAll(',', ''),
        ) ??
        0;
  }
}