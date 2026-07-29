import 'package:flutter/material.dart';
import 'package:selltrack/theme/app_colors.dart';

class ProductCard extends StatelessWidget {
  final String productName;
  final String barcode;
  final bool found;

  const ProductCard({
    super.key,
    required this.productName,
    required this.barcode,
    this.found = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.inventory_2,
                color: AppColors.primary,
                size: 36,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    barcode,
                    style: const TextStyle(
                      color: AppColors.subText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              found ? Icons.check_circle : Icons.cancel,
              color: found ? AppColors.success : AppColors.danger,
            ),
          ],
        ),
      ),
    );
  }
}