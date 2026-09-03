import 'package:flutter/material.dart';

import 'package:selltrack/screens/import/product_import_screen.dart';
import 'package:selltrack/screens/import/store_import_screen.dart';
import 'brand_focus_import_screen.dart';
import 'package:selltrack/screens/deployment/deployment_screen.dart';

class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Data'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildImportCard(
            context,
            icon: Icons.inventory_2,
            title: 'Product Master',
            subtitle: 'Import product information',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProductImportScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _buildImportCard(
            context,
            icon: Icons.store,
            title: 'Store Master',
            subtitle: 'Import store, PG & target',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const StoreImportScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _buildImportCard(
            context,
            icon: Icons.checklist,
            title: 'Brand Focus',
            subtitle: 'Import Brand Focus',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BrandFocusImportScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          _buildImportCard(
            context,
            icon: Icons.campaign_outlined,
            title: 'Deployment',
            subtitle: 'Deploy information to PG',
            onTap: () {
              Navigator.push(
               context,
               MaterialPageRoute(
                builder: (_) => const DeploymentScreen(),
      ),
    );
  },
),
        ],
      ),
    );
  }

  Widget _buildImportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.blue.shade50,
          child: Icon(
            icon,
            color: Colors.blue,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded),
        onTap: onTap,
      ),
    );
  }
}