/// ------------------------------------------------------------
/// SellTrack V5
/// File: goods_received_excel_reader.dart
/// Module: Inventory
/// Purpose: Excel Reader for Goods Received
///
/// Database Schema Version : V7
/// Architecture            : ADR-001
///
/// Responsibilities:
/// - Read .xlsx workbook
/// - Read first worksheet
/// - Detect header row
/// - Normalize header names
/// - Convert Excel rows to Map<String, dynamic>
///
/// NOTE:
/// - This class does NOT access SQLite.
/// - This class does NOT save data.
/// - Business validation belongs to GoodsReceivedImportService.
/// ------------------------------------------------------------

import 'dart:io';

import 'package:excel/excel.dart';

class GoodsReceivedExcelReader {
  GoodsReceivedExcelReader._();

  static final GoodsReceivedExcelReader instance =
      GoodsReceivedExcelReader._();

  // ============================================================
  // READ EXCEL FILE
  // ============================================================

  Future<List<Map<String, dynamic>>> readFile(
    String filePath,
  ) async {
    if (filePath.trim().isEmpty) {
      throw ArgumentError(
        'Đường dẫn file Excel không được để trống.',
      );
    }

    final file = File(filePath);

    if (!await file.exists()) {
      throw FileSystemException(
        'Không tìm thấy file Excel.',
        filePath,
      );
    }

    final extension =
        file.path.toLowerCase();

    if (!extension.endsWith('.xlsx')) {
      throw FormatException(
        'Chỉ hỗ trợ file Excel .xlsx.',
      );
    }

    final bytes = await file.readAsBytes();

    if (bytes.isEmpty) {
      throw FormatException(
        'File Excel không có dữ liệu.',
      );
    }

    final excel = Excel.decodeBytes(bytes);

    if (excel.tables.isEmpty) {
      throw FormatException(
        'Workbook không có worksheet.',
      );
    }

    // ----------------------------------------------------------
    // Use first worksheet
    // ----------------------------------------------------------

    final sheetName =
        excel.tables.keys.first;

    final sheet = excel.tables[sheetName];

    if (sheet == null) {
      throw FormatException(
        'Không thể đọc worksheet đầu tiên.',
      );
    }

    return _readSheet(sheet);
  }

  // ============================================================
  // READ SHEET
  // ============================================================

  List<Map<String, dynamic>> _readSheet(
    Sheet sheet,
  ) {
    final rows = sheet.rows;

    if (rows.isEmpty) {
      throw FormatException(
        'Worksheet không có dữ liệu.',
      );
    }

    // ----------------------------------------------------------
    // Find header row
    // ----------------------------------------------------------

    final headerRowIndex =
        _findHeaderRow(rows);

    if (headerRowIndex < 0) {
      throw FormatException(
        'Không tìm thấy dòng tiêu đề Excel.',
      );
    }

    final headers =
        _buildHeaders(
      rows[headerRowIndex],
    );

    if (headers.isEmpty) {
      throw FormatException(
        'Dòng tiêu đề Excel không hợp lệ.',
      );
    }

    // ----------------------------------------------------------
    // Barcode is mandatory
    // ----------------------------------------------------------

    final hasBarcode =
        headers.contains('barcode');

    if (!hasBarcode) {
      throw FormatException(
        'File Excel phải có cột Barcode.',
      );
    }

    final List<Map<String, dynamic>> result = [];

    // ----------------------------------------------------------
    // Read data rows
    // ----------------------------------------------------------

    for (
      int rowIndex = headerRowIndex + 1;
      rowIndex < rows.length;
      rowIndex++
    ) {
      final row = rows[rowIndex];

      if (_isEmptyRow(row)) {
        continue;
      }

      final Map<String, dynamic> data = {};

      for (
        int columnIndex = 0;
        columnIndex < headers.length;
        columnIndex++
      ) {
        final header =
            headers[columnIndex];

        if (header.isEmpty) {
          continue;
        }

        final value =
            columnIndex < row.length
                ? _cellValue(row[columnIndex])
                : null;

        data[header] = value;
      }

      // --------------------------------------------------------
      // Ignore rows without any useful value
      // --------------------------------------------------------

      if (_isEmptyMap(data)) {
        continue;
      }

      result.add(data);
    }

    if (result.isEmpty) {
      throw FormatException(
        'Worksheet không có dòng dữ liệu hợp lệ.',
      );
    }

    return result;
  }

  // ============================================================
  // FIND HEADER ROW
  // ============================================================

  int _findHeaderRow(
    List<List<Data?>> rows,
  ) {
    for (int rowIndex = 0;
        rowIndex < rows.length;
        rowIndex++) {
      final row = rows[rowIndex];

      for (final cell in row) {
        final value =
            _cellValue(cell);

        if (value == null) {
          continue;
        }

        final normalized =
            _normalizeHeader(
          value.toString(),
        );

        if (normalized == 'barcode') {
          return rowIndex;
        }
      }
    }

    return -1;
  }

  // ============================================================
  // BUILD HEADERS
  // ============================================================

  List<String> _buildHeaders(
    List<Data?> row,
  ) {
    final headers = <String>[];

    for (final cell in row) {
      final value =
          _cellValue(cell);

      if (value == null) {
        headers.add('');
        continue;
      }

      headers.add(
        _normalizeHeader(
          value.toString(),
        ),
      );
    }

    return headers;
  }

  // ============================================================
  // NORMALIZE HEADER
  // ============================================================

  String _normalizeHeader(
    String value,
  ) {
    final text =
        value.trim();

    if (text.isEmpty) {
      return '';
    }

    final lower =
        text.toLowerCase();

    // ----------------------------------------------------------
    // Barcode
    // ----------------------------------------------------------

    if (lower == 'barcode' ||
        lower == 'bar code' ||
        lower == 'mã vạch') {
      return 'barcode';
    }

    // ----------------------------------------------------------
    // SKU
    // ----------------------------------------------------------

    if (lower == 'sku' ||
        lower == 'sku code' ||
        lower == 'sku_code' ||
        lower == 'sku id') {
      return 'sku_code';
    }

    // ----------------------------------------------------------
    // Product Name
    // ----------------------------------------------------------

    if (lower == 'sku name' ||
        lower == 'product name' ||
        lower == 'product_name' ||
        lower == 'tên hàng' ||
        lower == 'tên sản phẩm') {
      return 'product_name';
    }

    // ----------------------------------------------------------
    // Unit Price
    // ----------------------------------------------------------

    if (lower == 'price' ||
        lower == 'unit price' ||
        lower == 'unit_price' ||
        lower == 'đơn giá') {
      return 'unit_price';
    }

    // ----------------------------------------------------------
    // Total Value
    // ----------------------------------------------------------

    if (lower == 'total' ||
        lower == 'total value' ||
        lower == 'total_value' ||
        lower == 'tổng tiền') {
      return 'total_value';
    }

    // ----------------------------------------------------------
    // Direct Qty
    // ----------------------------------------------------------

    if (lower == 'qty' ||
        lower == 'quantity' ||
        lower == 'received qty' ||
        lower == 'received_qty' ||
        lower == 'số lượng') {
      return 'received_qty';
    }

    // ----------------------------------------------------------
    // GR 1
    // ----------------------------------------------------------

    if (_isReceivedHeader(
      lower,
      1,
    )) {
      return 'received_1';
    }

    // ----------------------------------------------------------
    // GR 2
    // ----------------------------------------------------------

    if (_isReceivedHeader(
      lower,
      2,
    )) {
      return 'received_2';
    }

    // ----------------------------------------------------------
    // GR 3
    // ----------------------------------------------------------

    if (_isReceivedHeader(
      lower,
      3,
    )) {
      return 'received_3';
    }

    // ----------------------------------------------------------
    // GR 4
    // ----------------------------------------------------------

    if (_isReceivedHeader(
      lower,
      4,
    )) {
      return 'received_4';
    }

    // ----------------------------------------------------------
    // Unknown header
    //
    // Keep it instead of throwing.
    // This allows future Excel columns.
    // ----------------------------------------------------------

    return lower
        .replaceAll(' ', '_');
  }

  // ============================================================
  // RECEIVED HEADER DETECTOR
  // ============================================================

  bool _isReceivedHeader(
    String value,
    int number,
  ) {
    final compact =
        value
            .replaceAll(' ', '')
            .replaceAll('_', '');

    final expectedNumber =
        number.toString();

    return compact == 'gr$expectedNumber' ||
        compact == 'nhap$expectedNumber' ||
        compact == 'nhậ$expectedNumber' ||
        compact == 'nhập$expectedNumber';
  }

  // ============================================================
  // CELL VALUE
  // ============================================================

  dynamic _cellValue(
    Data? cell,
  ) {
    if (cell == null) {
      return null;
    }

    final value =
        cell.value;

    if (value == null) {
      return null;
    }

    return value;
  }

  // ============================================================
  // EMPTY ROW
  // ============================================================

  bool _isEmptyRow(
    List<Data?> row,
  ) {
    for (final cell in row) {
      final value =
          _cellValue(cell);

      if (value == null) {
        continue;
      }

      if (value
          .toString()
          .trim()
          .isNotEmpty) {
        return false;
      }
    }

    return true;
  }

  // ============================================================
  // EMPTY MAP
  // ============================================================

  bool _isEmptyMap(
    Map<String, dynamic> data,
  ) {
    for (final value in data.values) {
      if (value == null) {
        continue;
      }

      if (value
          .toString()
          .trim()
          .isNotEmpty) {
        return false;
      }
    }

    return true;
  }
}