/// ------------------------------------------------------------
/// SellTrack
/// File: target_import_screen.dart
/// Module: Import
/// Purpose:
///   Import PG Profile + Store Mapping + KPI Target
///
/// Excel Format:
///   A = CDS Code
///   B = PG Code
///   C = Full Name
///   D = Store Code
///   E = Store Name
///   F = Target Overall July
///   G = Target Brand Focus July
///   H = Target Overall August
///   I = Target Brand Focus August
///   J = Target Overall September
///   K = Target Brand Focus September
///
/// Database Schema Version : V9
/// Author: OpenAI + Mr Quân
/// ------------------------------------------------------------

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../database/database_helper.dart';
import '../../database/tables.dart';

class TargetImportScreen extends StatefulWidget {
  const TargetImportScreen({
    super.key,
  });

  @override
  State<TargetImportScreen> createState() =>
      _TargetImportScreenState();
}

class _TargetImportScreenState
    extends State<TargetImportScreen> {
  bool _isLoading = false;

  String _statusMessage =
      'Chọn file Excel Target PG';

  String _selectedFileName = '';

  int _successPgCount = 0;
  int _successTargetCount = 0;

  int _failedRowCount = 0;

  final int _currentYear = DateTime.now().year;

  // ============================================================
  // IMPORT EXCEL
  // ============================================================

  Future<void> _importTargetsFromExcel() async {
    if (_isLoading) return;

    try {
      final FilePickerResult? result =
          await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'xlsx',
          'xls',
        ],
      );

      if (result == null ||
          result.files.single.path == null) {
        return;
      }

      final String path =
          result.files.single.path!;

      final String fileName =
          result.files.single.name;

      setState(() {
        _isLoading = true;
        _selectedFileName = fileName;

        _statusMessage =
            'Đang đọc file Excel...';

        _successPgCount = 0;
        _successTargetCount = 0;
        _failedRowCount = 0;
      });

      // ========================================================
      // READ EXCEL
      // ========================================================

      final File file = File(path);

      final List<int> bytes =
          await file.readAsBytes();

      final Excel excel =
          Excel.decodeBytes(bytes);

      if (excel.tables.isEmpty) {
        throw Exception(
          'File Excel không có Sheet.',
        );
      }

      final String sheetName =
          excel.tables.keys.first;

      final Sheet? sheet =
          excel.tables[sheetName];

      if (sheet == null) {
        throw Exception(
          'Không đọc được Sheet Excel.',
        );
      }

      if (sheet.maxRows <= 1) {
        throw Exception(
          'File Excel không có dữ liệu.',
        );
      }

      // ========================================================
      // DATABASE
      // ========================================================

      final Database db =
          await DatabaseHelper.instance.database;

      final FirebaseFirestore firestore =
          FirebaseFirestore.instance;

      int importedPgs = 0;
      int importedTargets = 0;
      int failedRows = 0;

      // ========================================================
      // READ EACH ROW
      // ========================================================

      for (
        int rowIndex = 1;
        rowIndex < sheet.maxRows;
        rowIndex++
      ) {
        try {
          final List<Data?> row =
              sheet.rows[rowIndex];

          if (row.isEmpty) {
            continue;
          }

          // ======================================================
          // EXCEL MAPPING
          //
          // A = 0
          // B = 1
          // C = 2
          // D = 3
          // E = 4
          // F = 5
          // G = 6
          // H = 7
          // I = 8
          // J = 9
          // K = 10
          // ======================================================

          final String cdsCode =
              _cellString(
            row,
            0,
          );

          final String userCode =
              _cellString(
            row,
            1,
          ).toUpperCase();

          final String fullName =
              _cellString(
            row,
            2,
          );

          final String storeCode =
              _cellString(
            row,
            3,
          );

          final String storeName =
              _cellString(
            row,
            4,
          );

          // ======================================================
          // VALIDATION
          // ======================================================

          if (userCode.isEmpty) {
            continue;
          }

          // Header protection
          if (userCode == 'PG CODE' ||
              userCode == 'USER CODE') {
            continue;
          }

          // ======================================================
          // TARGET DATA
          // ======================================================

          final List<_TargetMonthData>
              monthsData = [
            _TargetMonthData(
              month: 7,
              targetSales: _parseDouble(
                _cellValue(
                  row,
                  5,
                ),
              ),
              targetFocus: _parseDouble(
                _cellValue(
                  row,
                  6,
                ),
              ),
            ),
            _TargetMonthData(
              month: 8,
              targetSales: _parseDouble(
                _cellValue(
                  row,
                  7,
                ),
              ),
              targetFocus: _parseDouble(
                _cellValue(
                  row,
                  8,
                ),
              ),
            ),
            _TargetMonthData(
              month: 9,
              targetSales: _parseDouble(
                _cellValue(
                  row,
                  9,
                ),
              ),
              targetFocus: _parseDouble(
                _cellValue(
                  row,
                  10,
                ),
              ),
            ),
          ];

          // ======================================================
          // SQLITE TRANSACTION
          // ======================================================

          await db.transaction(
            (txn) async {
              // --------------------------------------------------
              // 1. USER PROFILE
              // --------------------------------------------------

              await txn.insert(
                DBTables.userProfile,
                {
                  'user_code': userCode,
                  'full_name':
                      fullName.isNotEmpty
                          ? fullName
                          : userCode,
                  'role': 'PG',
                  'cds_code': cdsCode,
                  'store_code': storeCode,
                  'store_name': storeName,
                  'is_active': 1,
                },
                conflictAlgorithm:
                    ConflictAlgorithm.replace,
              );

              // --------------------------------------------------
              // 2. KPI TARGET
              // --------------------------------------------------

              for (
                final monthData
                    in monthsData
              ) {
                final String monthYear =
                    '$_currentYear-'
                    '${monthData.month.toString().padLeft(2, '0')}';

                await txn.insert(
                  DBTables.kpiTarget,
                  {
                    'user_code':
                        userCode,
                    'month_year':
                        monthYear,
                    'target_sales':
                        monthData
                            .targetSales,
                    'target_brand_focus':
                        monthData
                            .targetFocus,
                    'working_days': 26,
                    'passed_days': 0,
                  },
                  conflictAlgorithm:
                      ConflictAlgorithm.replace,
                );

                importedTargets++;
              }
            },
          );

          // ======================================================
          // FIRESTORE USER
          // ======================================================

          await firestore
              .collection('users')
              .doc(userCode)
              .set(
            {
              'user_code': userCode,
              'full_name': fullName,
              'role': 'PG',
              'cds_code': cdsCode,
              'store_code': storeCode,
              'store_name': storeName,
              'active': true,
              'updated_at':
                  FieldValue
                      .serverTimestamp(),
            },
            SetOptions(
              merge: true,
            ),
          );

          // ======================================================
          // FIRESTORE TARGET
          // ======================================================

          for (
            final monthData
                in monthsData
          ) {
            final String monthYear =
                '$_currentYear-'
                '${monthData.month.toString().padLeft(2, '0')}';

            final String targetDocId =
                '${userCode}_$monthYear';

            await firestore
                .collection('kpi_targets')
                .doc(targetDocId)
                .set(
              {
                'user_code':
                    userCode,
                'month_year':
                    monthYear,
                'target_sales':
                    monthData
                        .targetSales,
                'target_brand_focus':
                    monthData
                        .targetFocus,
                'working_days': 26,
                'passed_days': 0,
                'updated_at':
                    FieldValue
                        .serverTimestamp(),
              },
              SetOptions(
                merge: true,
              ),
            );
          }

          importedPgs++;
        } catch (e) {
          failedRows++;

          debugPrint(
            'Target import row '
            '$rowIndex error: $e',
          );
        }
      }

      // ========================================================
      // RESULT
      // ========================================================

      if (!mounted) return;

      setState(() {
        _isLoading = false;

        _successPgCount =
            importedPgs;

        _successTargetCount =
            importedTargets;

        _failedRowCount =
            failedRows;

        if (failedRows == 0) {
          _statusMessage =
              'Import thành công!\n\n'
              'PG: $importedPgs\n'
              'Target: $importedTargets\n'
              'Database: SQLite + Firestore';
        } else {
          _statusMessage =
              'Import hoàn tất!\n\n'
              'PG thành công: $importedPgs\n'
              'Target: $importedTargets\n'
              'Dòng lỗi: $failedRows';
        }
      });
    } catch (e) {
      debugPrint(
        'Target Import Error: $e',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;

        _statusMessage =
            'Lỗi Import Target:\n$e';
      });
    }
  }

  // ============================================================
  // CELL VALUE
  // ============================================================

  dynamic _cellValue(
    List<Data?> row,
    int index,
  ) {
    if (index >= row.length) {
      return null;
    }

    return row[index]?.value;
  }

  // ============================================================
  // CELL STRING
  // ============================================================

  String _cellString(
    List<Data?> row,
    int index,
  ) {
    final dynamic value =
        _cellValue(
      row,
      index,
    );

    if (value == null) {
      return '';
    }

    return value
        .toString()
        .trim();
  }

  // ============================================================
  // PARSE DOUBLE
  // ============================================================

  double _parseDouble(
    dynamic value,
  ) {
    if (value == null) {
      return 0;
    }

    String text =
        value.toString().trim();

    if (text.isEmpty) {
      return 0;
    }

    // Remove common formatting
    text = text
        .replaceAll(',', '')
        .replaceAll('đ', '')
        .replaceAll('Đ', '')
        .replaceAll(' ', '');

    return double.tryParse(text) ?? 0;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final bool hasResult =
        _successPgCount > 0 ||
        _successTargetCount > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Import Target PG',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              // ==================================================
              // ICON
              // ==================================================

              const SizedBox(
                height: 20,
              ),

              const Icon(
                Icons.track_changes,
                size: 80,
                color: Colors.teal,
              ),

              const SizedBox(
                height: 20,
              ),

              // ==================================================
              // FILE NAME
              // ==================================================

              if (_selectedFileName
                  .isNotEmpty)
                Card(
                  child: Padding(
                    padding:
                        const EdgeInsets.all(
                      14,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.description,
                          color:
                              Colors.teal,
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Text(
                            _selectedFileName,
                            maxLines: 2,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight
                                      .w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(
                height: 12,
              ),

              // ==================================================
              // STATUS
              // ==================================================

              Container(
                padding:
                    const EdgeInsets.all(
                  16,
                ),
                decoration:
                    BoxDecoration(
                  color: _statusMessage
                          .contains('Lỗi')
                      ? Colors.red.shade50
                      : Colors.grey.shade50,
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child: Text(
                  _statusMessage,
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color:
                        _statusMessage
                                .contains(
                              'Lỗi',
                            )
                            ? Colors.red
                            : Colors.black87,
                  ),
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              // ==================================================
              // LOADING
              // ==================================================

              if (_isLoading)
                const Padding(
                  padding:
                      EdgeInsets.all(20),
                  child: Center(
                    child:
                        CircularProgressIndicator(
                      color: Colors.teal,
                    ),
                  ),
                )
              else
                // ================================================
                // IMPORT BUTTON
                // ================================================
                ElevatedButton.icon(
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.teal,
                    foregroundColor:
                        Colors.white,
                    padding:
                        const EdgeInsets
                            .symmetric(
                      vertical: 14,
                    ),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        10,
                      ),
                    ),
                  ),
                  onPressed:
                      _importTargetsFromExcel,
                  icon: const Icon(
                    Icons.file_upload_outlined,
                  ),
                  label: const Text(
                    'Chọn File Target Excel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ),

              const SizedBox(
                height: 24,
              ),

              // ==================================================
              // SUCCESS SUMMARY
              // ==================================================

              if (hasResult)
                Card(
                  color:
                      Colors.green.shade50,
                  child: Padding(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons
                                  .check_circle,
                              color:
                                  Colors.green,
                            ),
                            SizedBox(
                              width: 8,
                            ),
                            Text(
                              'Kết quả Import',
                              style:
                                  TextStyle(
                                fontSize:
                                    16,
                                fontWeight:
                                    FontWeight
                                        .bold,
                                color:
                                    Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        Text(
                          'PG: $_successPgCount',
                        ),
                        Text(
                          'Target: $_successTargetCount',
                        ),
                        if (_failedRowCount >
                            0)
                          Text(
                            'Dòng lỗi: $_failedRowCount',
                            style:
                                const TextStyle(
                              color:
                                  Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(
                height: 20,
              ),

              // ==================================================
              // EXCEL FORMAT
              // ==================================================

              Card(
                color:
                    Colors.teal.shade50,
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      const Text(
                        '📋 Định dạng Excel chuẩn',
                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Colors.teal,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      _buildColumnRow(
                        'A',
                        'CDS Code',
                      ),

                      _buildColumnRow(
                        'B',
                        'PG Code',
                      ),

                      _buildColumnRow(
                        'C',
                        'Tên Nhân viên',
                      ),

                      _buildColumnRow(
                        'D',
                        'Store Code',
                      ),

                      _buildColumnRow(
                        'E',
                        'Store Name',
                      ),

                      _buildColumnRow(
                        'F',
                        'Target Overall - Tháng 7',
                      ),

                      _buildColumnRow(
                        'G',
                        'Target Focus - Tháng 7',
                      ),

                      _buildColumnRow(
                        'H',
                        'Target Overall - Tháng 8',
                      ),

                      _buildColumnRow(
                        'I',
                        'Target Focus - Tháng 8',
                      ),

                      _buildColumnRow(
                        'J',
                        'Target Overall - Tháng 9',
                      ),

                      _buildColumnRow(
                        'K',
                        'Target Focus - Tháng 9',
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      const Text(
                        'Working Days mặc định: 26 ngày/tháng',
                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // COLUMN ROW
  // ============================================================

  Widget _buildColumnRow(
    String column,
    String description,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              column,
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.bold,
                color:
                    Colors.teal,
              ),
            ),
          ),
          Expanded(
            child: Text(
              description,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TARGET MONTH DATA
// ============================================================

class _TargetMonthData {
  final int month;
  final double targetSales;
  final double targetFocus;

  const _TargetMonthData({
    required this.month,
    required this.targetSales,
    required this.targetFocus,
  });
}