import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../services/product_service.dart';
import 'widgets/product_tile.dart';

class ProductMasterScreen extends StatefulWidget {
  const ProductMasterScreen({super.key});

  @override
  State<ProductMasterScreen> createState() => _ProductMasterScreenState();
}

class _ProductMasterScreenState extends State<ProductMasterScreen> {
  final ProductService _productService = ProductService.instance;
  final TextEditingController _searchController = TextEditingController();

  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final products = await _productService.getAll();

    if (!mounted) return;

    setState(() {
      _products = products;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchProducts(String keyword) {
    final lower = keyword.toLowerCase();

    setState(() {
      _products = _products.where((p) {
        return p.barcode.toLowerCase().contains(lower) ||
            p.skuCode.toLowerCase().contains(lower) ||
            p.name.toLowerCase().contains(lower) ||
            p.brand.toLowerCase().contains(lower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Master"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: _searchProducts,
              decoration: const InputDecoration(
                hintText: "Search...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _products.isEmpty
                      ? const Center(
                          child: Text("No products"),
                        )
                      : ListView.builder(
                          itemCount: _products.length,
                          itemBuilder: (_, index) {
                            return ProductTile(
                              product: _products[index],
                            );
                          },
                        ),
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2),
                title: const Text("Total Products"),
                trailing: Text(
                  _products.length.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}