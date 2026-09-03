import 'package:flutter/material.dart';

import 'report_product.dart';
import 'report_item.dart';

class ReportProductList extends StatelessWidget {
  final List<ReportProduct> products;

  const ReportProductList({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No products scanned.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];

        return ReportItem(
          name: product.name,
          barcode: product.barcode,
          qty: product.qty,
          sales: product.sales,
        );
      },
    );
  }
}