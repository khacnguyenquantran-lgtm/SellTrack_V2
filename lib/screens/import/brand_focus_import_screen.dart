import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:selltrack/services/brand_focus_import_service.dart';

class BrandFocusImportScreen extends StatefulWidget {
  const BrandFocusImportScreen({super.key});

  @override
  State<BrandFocusImportScreen> createState() =>
      _BrandFocusImportScreenState();
}

class _BrandFocusImportScreenState
    extends State<BrandFocusImportScreen> {
  final BrandFocusImportService _importService =
      BrandFocusImportService();

  File? selectedFile;

  String fileName = 'No file selected';
  bool isImporting = false;

  // ============================================================
  // Select Excel
  // ============================================================

  Future<void> selectExcelFile() async {
    debugPrint(
      '===== SELECT BRAND FOCUS FILE =====',
    );

    try {
      final result =
          await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result == null) {
        debugPrint('User cancelled file picker.');
        return;
      }

      final path = result.files.single.path;

      if (path == null) {
        throw Exception(
          'Selected file path is not available.',
        );
      }

      final file = File(path);

      setState(() {
        selectedFile = file;
        fileName = result.files.single.name;
      });

      debugPrint(
        'Selected Brand Focus file: ${file.path}',
      );
    } catch (e) {
      debugPrint(
        'Brand Focus File Picker Error: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    }
  }

  // ============================================================
  // Import
  // ============================================================

  Future<void> importExcel() async {
    if (selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select an Excel file first.',
          ),
        ),
      );

      return;
    }

    setState(() {
      isImporting = true;
    });

    try {
      final result =
          await _importService.importBrandFocus(
        selectedFile!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text(
            'Brand Focus import completed.\n'
            'Imported : ${result.imported}\n'
            'Updated  : ${result.updated}\n'
            'Database : ${result.databaseCount}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Import failed: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isImporting = false;
        });
      }
    }
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Brand Focus Import'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 30),

            const Icon(
              Icons.checklist,
              size: 90,
              color: Colors.blue,
            ),

            const SizedBox(height: 24),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.description,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        fileName,
                        overflow:
                            TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isImporting
                    ? null
                    : selectExcelFile,
                icon: const Icon(
                  Icons.folder_open,
                ),
                label: const Text(
                  'Select Excel File',
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isImporting
                    ? null
                    : importExcel,
                icon: const Icon(
                  Icons.upload,
                ),
                label: Text(
                  isImporting
                      ? 'Importing...'
                      : 'Import',
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (isImporting)
              const Center(
                child:
                    CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}