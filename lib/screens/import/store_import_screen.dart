/// ------------------------------------------------------------
/// SellTrack
/// File: store_import_screen.dart
/// Module: Import
/// Purpose: Import Store Master, PG & Target from Excel
///
/// Excel Standard:
/// 0  = CDS Code
/// 1  = PG Code
/// 2  = Full Name
/// 3  = Store Code
/// 4  = Store Name
/// 5  = Target Overall 7
/// 6  = Target Focus Brand 7
/// 7  = Target Overall 8
/// 8  = Target Focus Brand 8
/// 9  = Target Overall 9
/// 10 = Target Focus Brand 9
///
/// Database Schema Version : V9
/// ------------------------------------------------------------

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../database/database_helper.dart';
import '../../database/tables.dart';

class StoreImportScreen extends StatefulWidget {
  const StoreImportScreen({Key? key}) : super(key: key);

  @override
  State<StoreImportScreen> createState() => _StoreImportScreenState();
}

class _StoreImportScreenState extends State<StoreImportScreen> {
  bool _isLoading = false;
  String _statusMessage = '';
  PlatformFile? _selectedFile;

  final int _currentYear = DateTime.now().year;

  // ============================================================
  // PICK FILE
  // ============================================================

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedFile = result.files.single;
          _statusMessage = '';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _statusMessage = 'Lỗi mở file: $e';
      });
    }
  }

  // ============================================================
  // IMPORT
  // ============================================================

  Future<void> _processImport() async {
    if (_selectedFile == null || _selectedFile!.path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn file Excel trước!'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Đang đọc dữ liệu...';
    });

    try {
      final file = File(_selectedFile!.path!);
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);

      if (excel.tables.isEmpty) {
        throw Exception('File Excel không có sheet.');
      }

      final sheetName = excel.tables.keys.first;
      final table = excel.tables[sheetName];

      if (table == null || table.maxRows <= 1) {
        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _statusMessage = 'File Excel không có dữ liệu!';
        });

        return;
      }

      final db = await DatabaseHelper.instance.database;
      final firestore = FirebaseFirestore.instance;

      int importedRows = 0;
      int importedStores = 0;
      int importedTargets = 0;

      debugPrint('');
      debugPrint('========================================');
      debugPrint('STORE MASTER IMPORT');
      debugPrint('========================================');
      debugPrint('File  : ${_selectedFile!.name}');
      debugPrint('Sheet : $sheetName');
      debugPrint('Rows  : ${table.maxRows}');
      debugPrint('========================================');

      // ========================================================
      // READ DATA ROW BY ROW
      // ========================================================

      for (int i = 1; i < table.maxRows; i++) {
        final row = table.rows[i];

        if (row.isEmpty) {
          continue;
        }

        // ------------------------------------------------------
        // Excel Mapping
        // ------------------------------------------------------

        final cdsCode = _readText(row, 0);

        final pgCode = _readText(
          row,
          1,
        ).toUpperCase();

        final fullName = _readText(row, 2);

        final storeCode = _readText(row, 3);

        final storeName = _readText(row, 4);

        // ------------------------------------------------------
        // Skip invalid rows
        // ------------------------------------------------------

        if (pgCode.isEmpty || pgCode == 'PG CODE') {
          continue;
        }

        debugPrint('');
        debugPrint('Row ${i + 1}');
        debugPrint('CDS Code   : $cdsCode');
        debugPrint('PG Code    : $pgCode');
        debugPrint('Full Name  : $fullName');
        debugPrint('Store Code : $storeCode');
        debugPrint('Store Name : $storeName');

        // ======================================================
        // STORE MASTER
        // ======================================================

        if (storeCode.isNotEmpty) {
          final normalizedStoreName =
              storeName.isNotEmpty ? storeName : storeCode;

          await db.insert(
            DBTables.store,
            {
              'store_code': storeCode,
              'store_name': normalizedStoreName,
              'is_active': 1,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          importedStores++;

          debugPrint(
            'STORE SAVED → '
            '$storeCode | $normalizedStoreName',
          );

          // ----------------------------------------------------
          // Firestore Store
          // ----------------------------------------------------

          await firestore
              .collection('stores')
              .doc(storeCode)
              .set(
            {
              'store_code': storeCode,
              'store_name': normalizedStoreName,
              'is_active': true,
              'updated_at': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        }

        // ======================================================
        // USER PROFILE
        // ======================================================

        await db.insert(
          DBTables.userProfile,
          {
            'user_code': pgCode,
            'full_name':
                fullName.isNotEmpty ? fullName : pgCode,
            'role': 'PG',
            'cds_code': cdsCode,
            'store_code': storeCode,
            'store_name': storeName,
            'is_active': 1,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        debugPrint(
          'USER PROFILE SAVED → '
          '$pgCode | $storeCode | $storeName',
        );

        // ------------------------------------------------------
        // Firestore User
        // ------------------------------------------------------

        await firestore
            .collection('users')
            .doc(pgCode)
            .set(
          {
            'user_code': pgCode,
            'full_name': fullName,
            'role': 'PG',
            'cds_code': cdsCode,
            'store_code': storeCode,
            'store_name': storeName,
            'active': true,
            'updated_at': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );

        // ======================================================
        // TARGET MASTER
        // ======================================================

        final months = [
          {
            'm': 7,
            'sales': _readCellValue(row, 5),
            'focus': _readCellValue(row, 6),
          },
          {
            'm': 8,
            'sales': _readCellValue(row, 7),
            'focus': _readCellValue(row, 8),
          },
          {
            'm': 9,
            'sales': _readCellValue(row, 9),
            'focus': _readCellValue(row, 10),
          },
        ];

        for (final item in months) {
          final month = item['m'] as int;

          final targetSales = _parseDouble(
            item['sales'],
          );

          final targetFocus = _parseDouble(
            item['focus'],
          );

          final monthYear =
              '$_currentYear-${month.toString().padLeft(2, '0')}';

          // ----------------------------------------------------
          // SQLite KPI Target
          // ----------------------------------------------------

          await db.insert(
            DBTables.kpiTarget,
            {
              'user_code': pgCode,
              'month_year': monthYear,
              'target_sales': targetSales,
              'target_brand_focus': targetFocus,
              'working_days': 26,
              'passed_days': 0,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          importedTargets++;

          debugPrint(
            'TARGET SAVED → '
            '$pgCode | $monthYear | '
            'Sales=$targetSales | Focus=$targetFocus',
          );

          // ----------------------------------------------------
          // Firestore KPI Target
          // ----------------------------------------------------

          final targetDocId =
              '${pgCode}_$monthYear';

          await firestore
              .collection('kpi_targets')
              .doc(targetDocId)
              .set(
            {
              'user_code': pgCode,
              'month_year': monthYear,
              'target_sales': targetSales,
              'target_brand_focus': targetFocus,
              'working_days': 26,
              'passed_days': 0,
              'updated_at':
                  FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        }

        importedRows++;
      }

      // ========================================================
      // IMPORT COMPLETED
      // ========================================================

      debugPrint('');
      debugPrint('========================================');
      debugPrint('IMPORT COMPLETED');
      debugPrint('========================================');
      debugPrint('PG Rows : $importedRows');
      debugPrint('Stores  : $importedStores');
      debugPrint('Targets : $importedTargets');
      debugPrint('========================================');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _statusMessage =
            'Thành công! Đã import '
            '$importedRows PG, '
            '$importedStores Store & '
            '$importedTargets Target.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Import thành công $importedRows PG',
          ),
        ),
      );
    } catch (e, s) {
      debugPrint('');
      debugPrint('========================================');
      debugPrint('STORE MASTER IMPORT ERROR');
      debugPrint('========================================');
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint('========================================');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _statusMessage =
            'Lỗi xử lý file: $e';
      });
    }
  }

  // ============================================================
  // READ TEXT
  // ============================================================

  String _readText(
    List<Data?> row,
    int index,
  ) {
    if (index >= row.length) {
      return '';
    }

    final cell = row[index];

    if (cell == null || cell.value == null) {
      return '';
    }

    final value = cell.value;

    return value.toString().trim();
  }

  // ============================================================
  // READ RAW CELL VALUE
  // ============================================================

  dynamic _readCellValue(
    List<Data?> row,
    int index,
  ) {
    if (index >= row.length) {
      return null;
    }

    final cell = row[index];

    if (cell == null) {
      return null;
    }

    return cell.value;
  }

  // ============================================================
  // PARSE DOUBLE
  // ============================================================

  double _parseDouble(dynamic value) {
    if (value == null) {
      return 0.0;
    }

    final str = value
        .toString()
        .replaceAll(',', '')
        .trim();

    return double.tryParse(str) ?? 0.0;
  }

  // ============================================================
  // BUILD UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Store Master Import',
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.store,
              size: 80,
              color: Colors.blue,
            ),

            const SizedBox(height: 24),

            // ==================================================
            // SELECTED FILE
            // ==================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius:
                    BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      _selectedFile?.name ??
                          'No file selected',
                      style: TextStyle(
                        fontSize: 15,
                        color: _selectedFile != null
                            ? Colors.black87
                            : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // STATUS
            // ==================================================

            if (_statusMessage.isNotEmpty) ...[
              const SizedBox(height: 12),

              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: _statusMessage
                          .contains('Lỗi')
                      ? Colors.red
                      : Colors.green.shade700,
                ),
              ),
            ],

            const SizedBox(height: 24),

            // ==================================================
            // SELECT FILE
            // ==================================================

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed:
                    _isLoading
                        ? null
                        : _pickFile,
                icon: const Icon(
                  Icons.folder_open,
                ),
                label: const Text(
                  'Select Excel File',
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.blue.shade700,
                  foregroundColor:
                      Colors.white,
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ==================================================
            // IMPORT
            // ==================================================

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed:
                    (_isLoading ||
                            _selectedFile == null)
                        ? null
                        : _processImport,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.upload,
                      ),
                label: Text(
                  _isLoading
                      ? 'Importing...'
                      : 'Import',
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.blue.shade800,
                  foregroundColor:
                      Colors.white,
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}