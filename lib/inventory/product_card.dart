import 'package:flutter/material.dart';

import 'package:selltrack/models/product.dart';

class ProductCard extends StatelessWidget {
  final Product? product;

  const ProductCard({
    super.key,
    this.product,
  });

  @override
  Widget build(BuildContext context) {
    if (product == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text(
              'Quét mã vạch để hiển thị sản phẩm',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoRow('Tên', product!.name),
            _infoRow('Barcode', product!.barcode),
            _infoRow('SKU', product!.skuCode),
            _infoRow('Brand', product!.brand),
            _infoRow('Category', product!.category),
            _infoRow(
              'Giá',
              '${product!.price.toStringAsFixed(0)} đ',
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}