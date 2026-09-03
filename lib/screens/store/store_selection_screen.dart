/// ------------------------------------------------------------
/// SellTrack
/// File: store_selection_screen.dart
/// Module: Store Selection
/// Purpose: Select / resolve store for logged-in user
/// ------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:selltrack/database/database_helper.dart';
import 'package:selltrack/screens/home/home_screen.dart';
import 'package:selltrack/services/store_master_sync_service.dart';

class StoreSelectionScreen extends StatefulWidget {
  /// Optional values allow LoginScreen to pass the current user/store
  /// directly, while keeping backward compatibility with:
  /// StoreSelectionScreen()
  final String? userCode;
  final String? storeCode;

  const StoreSelectionScreen({
    super.key,
    this.userCode,
    this.storeCode,
  });

  @override
  State<StoreSelectionScreen> createState() =>
      _StoreSelectionScreenState();
}

class _StoreSelectionScreenState
    extends State<StoreSelectionScreen> {
  int selectedStore = -1;

  List<Map<String, dynamic>> stores = [];

  bool isLoading = true;

  String currentUserCode = '';
  String currentStoreCode = '';
  String currentRole = 'PG';

  @override
  void initState() {
    super.initState();
    _loadStoresForUser();
  }

  // ============================================================
  // Load Current User / Store
  // ============================================================

  Future<void> _loadStoresForUser() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final prefs =
          await SharedPreferences.getInstance();

      // --------------------------------------------------------
      // Prefer values passed directly from LoginScreen.
      // Fallback to SharedPreferences for old flows.
      // --------------------------------------------------------

      currentUserCode =
          (widget.userCode ??
                  prefs.getString('current_user_code') ??
                  '')
              .trim()
              .toUpperCase();

      currentStoreCode =
          (widget.storeCode ??
                  prefs.getString('current_store_code') ??
                  '')
              .trim()
              .toUpperCase();

      currentRole =
          (prefs.getString('current_role') ?? 'PG')
              .trim()
              .toUpperCase();

      // ========================================================
      // STORE MASTER SYNC
      // Firebase -> SQLite
      //
      // If Firebase is unavailable, continue using the
      // previously synced SQLite Store Master.
      // ========================================================

      try {
        await StoreMasterSyncService.instance.syncStores();
      } catch (e) {
        debugPrint(
          'Store Master Sync skipped: $e',
        );
      }

      debugPrint('========================================');
      debugPrint('STORE SELECTION');
      debugPrint('User Code  : $currentUserCode');
      debugPrint('Store Code : $currentStoreCode');
      debugPrint('Role       : $currentRole');
      debugPrint('========================================');

      List<Map<String, dynamic>> storeList = [];

      // ========================================================
      // ADMIN / MANAGER / CDS / SUP
      // ========================================================

      if (currentRole == 'ADMIN' ||
          currentRole == 'MANAGER' ||
          currentRole == 'CDS' ||
          currentRole == 'SUP') {
        storeList =
            await DatabaseHelper.instance.getAllStores();
      } else {
        // ======================================================
        // PG
        // ======================================================

        storeList =
            await DatabaseHelper.instance.getStoresForUser(
          role: currentRole,
          userStoreCode: currentStoreCode,
        );
      }

      if (!mounted) return;

      // ========================================================
      // PG -> Automatically open Home
      // ========================================================

      if (currentRole == 'PG' &&
          storeList.isNotEmpty) {
        final store = storeList.first;

        final targetStoreCode =
            store['store_code']?.toString().trim() ??
                currentStoreCode;

        final targetStoreName =
            store['store_name']?.toString().trim();

        // IMPORTANT:
        // Never convert store_code into a fake store name.
        // Store Master must provide the real store_name.
        if (targetStoreName == null ||
            targetStoreName.isEmpty) {
          debugPrint(
            'Store Master missing store_name '
            'for store_code=$targetStoreCode',
          );

          setState(() {
            stores = [];
            isLoading = false;
          });

          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(
              storeName: targetStoreName,
              userCode: currentUserCode,
              storeCode: targetStoreCode,
            ),
          ),
        );

        return;
      }

      // ========================================================
      // Show Store List
      // ========================================================

      setState(() {
        stores = storeList;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Lỗi khi load danh sách cửa hàng: $e',
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // ============================================================
  // Open Home For Selected Store
  // ============================================================

  void _openStore(
    Map<String, dynamic> store,
  ) {
    final storeName =
        store['store_name']?.toString().trim();

    final storeCode =
        store['store_code']?.toString().trim() ?? '';

    // IMPORTANT:
    // Never convert store_code into a fake store name.
    if (storeName == null || storeName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tên cửa hàng chưa có trong Store Master.',
          ),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          storeName: storeName,
          userCode: currentUserCode,
          storeCode: storeCode,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Store'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            const Text(
              'Store list',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // LOADING
            // ==================================================

            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )

            // ==================================================
            // EMPTY
            // ==================================================

            else if (stores.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'No store assigned to this account.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              )

            // ==================================================
            // STORE LIST
            // ==================================================

            else
              Expanded(
                child: ListView.builder(
                  itemCount: stores.length,
                  itemBuilder:
                      (context, index) {
                    final store =
                        stores[index];

                    final storeName =
                        store['store_name']
                                ?.toString() ??
                            'Unknown Store';

                    final storeCode =
                        store['store_code']
                                ?.toString() ??
                            '';

                    return ListTile(
                      leading:
                          const Icon(
                        Icons.store,
                      ),
                      title:
                          Text(storeName),
                      subtitle:
                          Text(
                        'Code: $storeCode',
                      ),
                      selected:
                          selectedStore ==
                              index,
                      trailing:
                          selectedStore ==
                                  index
                              ? const Icon(
                                  Icons.check_circle,
                                  color:
                                      Colors.green,
                                )
                              : const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                ),
                      onTap: () {
                        setState(() {
                          selectedStore =
                              index;
                        });

                        _openStore(store);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
