import 'package:flutter/material.dart';

class ProductImportScreen extends StatefulWidget {
  const ProductImportScreen({super.key});

  @override
  State<ProductImportScreen> createState() =>
      _ProductImportScreenState();
}

class _ProductImportScreenState extends State<ProductImportScreen> {
  String fileName = "No file selected";

  bool isImporting = false;

  void selectExcelFile() {
    // TODO:
    // FilePicker.platform.pickFiles(...)
  }

  void importExcel() {
    if (fileName == "No file selected") {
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

    // TODO:
    // Read Excel
    // Validate data
    // Save to SQLite

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;

      setState(() {
        isImporting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Import completed successfully."),
        ),
      );
    });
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