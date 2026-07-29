import 'package:flutter/material.dart';

import 'package:selltrack/screens/report/report_screen.dart';
import 'package:selltrack/screens/scan/scan_screen.dart';
import 'package:selltrack/widgets/cards/dashboard_card.dart';

class HomeScreen extends StatefulWidget {
  final String storeName;

  const HomeScreen({
    super.key,
    required this.storeName,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SellTrack'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '🏪 ${widget.storeName}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                DashboardCard(
                  icon: Icons.qr_code_scanner,
                  title: 'Scan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScanScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(width: 16),

                DashboardCard(
                  icon: Icons.description,
                  title: 'Report',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReportScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                DashboardCard(
                  icon: Icons.sync,
                  title: 'Sync',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sync feature is coming soon'),
                      ),
                    );
                  },
                ),

                const SizedBox(width: 16),

                DashboardCard(
                  icon: Icons.settings,
                  title: 'Settings',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Settings feature is coming soon'),
                      ),
                    );
                  },
                ),
              ],
            ),

            const Spacer(),

            const Center(
              child: Text(
                'SellTrack V0.2',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}