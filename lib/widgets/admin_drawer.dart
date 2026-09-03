/*
==========================================
SellTrack V1
File : admin_drawer.dart
Status : READY
Author : OpenAI + Quân
==========================================
*/

import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
// Đảm bảo import đúng file chứa màn hình Import của bạn
import '../screens/import/import_screen.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text(
                "Quân Trần",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text("CDS007"),
              currentAccountPicture: CircleAvatar(
                child: Icon(Icons.person, size: 40),
              ),
            ),

            // Dashboard
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            const Divider(),

            // Administration
            const Padding(
              padding: EdgeInsets.only(left: 16, bottom: 8),
              child: Text(
                "Administration",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),

            // Import Data
            ListTile(
              leading: const Icon(Icons.inventory_2),
              title: const Text("Import Data"),
              subtitle: const Text(
                "Product • Store • Brand • Deployment",
              ),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    // LƯU Ý: Thay 'ImportScreen' bằng tên class chính xác
                    // đang được định nghĩa trong file import_screen.dart của bạn
                    builder: (_) => const ImportScreen(), 
                  ),
                );
              },
            ),

            const Divider(),

            // Settings
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            // Sign out
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Sign out"),
              onTap: () async {
                final navigator = Navigator.of(context);

                final shouldSignOut = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text("Sign out"),
                      content: const Text(
                        "Bạn có chắc muốn đăng xuất khỏi SellTrack?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },
                          child: const Text("Hủy"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, true);
                          },
                          child: const Text("Sign out"),
                        ),
                      ],
                    );
                  },
                );

                if (shouldSignOut != true) {
                  return;
                }

                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}