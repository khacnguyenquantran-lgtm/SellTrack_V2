import 'package:flutter/material.dart';

import 'package:selltrack/screens/report/report_item.dart';

class ReportProductList extends StatelessWidget {
  const ReportProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> products = [
      {
        "name": "Colgate Total 150g",
        "barcode": "885000000001",
        "qty": 5,
        "sales": 325000,
      },
      {
        "name": "Colgate MaxFresh 150g",
        "barcode": "885000000002",
        "qty": 8,
        "sales": 520000,
      },
      {
        "name": "Colgate Optic White 100g",
        "barcode": "885000000003",
        "qty": 3,
        "sales": 285000,
      },
      {
        "name": "Colgate Plax Peppermint 500ml",
        "barcode": "885000000004",
        "qty": 4,
        "sales": 396000,
      },
      {
        "name": "Colgate Slim Soft Charcoal",
        "barcode": "885000000005",
        "qty": 6,
        "sales": 234000,
      },
      {
        "name": "Colgate Kids 80g",
        "barcode": "885000000006",
        "qty": 2,
        "sales": 78000,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];

        return ReportItem(
          name: product["name"] as String,
          barcode: product["barcode"] as String,
          qty: product["qty"] as int,
          sales: product["sales"] as int,
        );
      },
    );
  }
}