import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../services/excel_import_service.dart';
import '../../services/product_import_service.dart';

class ProductImportScreen extends StatefulWidget {
  const ProductImportScreen({super.key});

  @override
  State<ProductImportScreen> createState() => _ProductImportScreenState();
}

class _ProductImportScreenState extends State<ProductImportScreen> {
  final ProductImportService importService = ProductImportService();

  File? selectedFile;

  String fileName = "No file selected";
  bool isImporting = false;

  Future<void> selectExcelFile() async {
    debugPrint("===== SELECT EXCEL BUTTON PRESSED =====");

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        final file = File(result.files.single.path!);

        setState(() {
          selectedFile = file;
          fileName = result.files.single.name;
        });

        debugPrint("Selected file: ${file.path}");

        // Kiểm tra Excel có đọc được hay không
        final products = await ExcelImportService().readExcel(file);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Selected: $fileName\nFound ${products.length} products.",
            ),
          ),
        );
      } else {
        debugPrint("User cancelled file picker.");
      }
    } catch (e) {
      debugPrint("File Picker Error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }
  }

  Future<void> importExcel() async {
    if (selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select an Excel file first."),
        ),
      );
      return;
    }

    setState(() {
      isImporting = true;
    });

    try {
      // IMPORT THẬT VÀO SQLITE
      final result = await importService.importProducts(selectedFile!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text(
            "Import completed successfully.\n"
            "Imported : ${result.imported}\n"
            "Database : ${result.databaseCount}",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Import failed: $e"),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Import"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 30),

            const Icon(
              Icons.table_view,
              size: 90,
              color: Colors.blue,
            ),

            const SizedBox(height: 24),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.description),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        fileName,
                        overflow: TextOverflow.ellipsis,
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
                onPressed: isImporting ? null : selectExcelFile,
                icon: const Icon(Icons.folder_open),
                label: const Text("Select Excel File"),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isImporting ? null : importExcel,
                icon: const Icon(Icons.upload),
                label: Text(
                  isImporting ? "Importing..." : "Import",
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (isImporting)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}