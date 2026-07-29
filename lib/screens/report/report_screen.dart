import 'package:flutter/material.dart';

import 'package:selltrack/screens/report/report_product_list.dart';
import 'package:selltrack/screens/report/report_summary_card.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Report'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ReportSummaryCard(),

              SizedBox(height: 24),

              Text(
                'Product List',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 12),

              ReportProductList(),
            ],
          ),
        ),
      ),
    );
  }
}