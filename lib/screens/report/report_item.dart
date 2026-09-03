import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportItem extends StatelessWidget {
  final String name;
  final String barcode;
  final int qty;
  final double sales;

  const ReportItem({
    super.key,
    required this.name,
    required this.barcode,
    required this.qty,
    required this.sales,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat('#,##0');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.inventory_2,
                  color: Colors.green,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(width: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Qty: $qty',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              'Barcode: $barcode',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const Divider(height: 24),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${currency.format(sales)} đ',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}