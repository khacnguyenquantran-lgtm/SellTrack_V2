import 'package:flutter/material.dart';

class QuantityPanel extends StatelessWidget {
  final int quantity;

  final TextEditingController quantityController;
  final TextEditingController priceController;

  final ValueChanged<String>? onQuantityChanged;

  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;

  const QuantityPanel({
    super.key,
    required this.quantity,
    required this.quantityController,
    required this.priceController,
    this.onQuantityChanged,
    this.onIncrease,
    this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'SỐ LƯỢNG TỒN',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5B4BDB),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: onDecrease,
                  icon: const Icon(
                    Icons.remove_circle,
                  ),
                  color: Colors.red,
                  iconSize: 42,
                ),

                const SizedBox(width: 18),

                SizedBox(
                  width: 80,
                  child: TextField(
                    controller:
                        quantityController,
                    keyboardType:
                        TextInputType.number,
                    textAlign: TextAlign.center,
                    onChanged:
                        onQuantityChanged,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight:
                          FontWeight.bold,
                    ),
                    decoration:
                        const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(
                        vertical: 8,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 18),

                IconButton(
                  onPressed: onIncrease,
                  icon: const Icon(
                    Icons.add_circle,
                  ),
                  color:
                      Color(0xFF5B4BDB),
                  iconSize: 42,
                ),
              ],
            ),

            const SizedBox(height: 24),

            TextField(
              controller: priceController,
              keyboardType:
                  TextInputType.number,
              readOnly: true,
              decoration:
                  const InputDecoration(
                labelText: 'Giá',
                prefixText: 'đ ',
                border:
                    OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}