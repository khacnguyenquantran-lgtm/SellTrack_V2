/// ------------------------------------------------------------
/// SellTrack
/// File: sync_screens.dart
/// Module: Sync
/// Purpose: Cloud / Local data synchronization screen
/// ------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/firebase_sync_service.dart';
import 'home/home_screen.dart';

class SyncScreen extends StatefulWidget {
  final String? userCode;
  final String? storeCode;
  final String? storeName;

  const SyncScreen({
    super.key,
    this.userCode,
    this.storeCode,
    this.storeName,
  });

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _isSyncing = false;

  String _statusText = 'Sẵn sàng đồng bộ dữ liệu';

  String _currentUserCode = '';
  String _currentStoreCode = '';
  String _currentStoreName = '';


  @override
  void initState() {
    super.initState();
    _loadUserContext();
  }

  // ============================================================
  // Load User / Store Context
  // ============================================================

  Future<void> _loadUserContext() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _currentUserCode =
          (widget.userCode ??
                  prefs.getString('current_user_code') ??
                  '')
              .trim()
              .toUpperCase();

      _currentStoreCode =
          (widget.storeCode ??
                  prefs.getString('current_store_code') ??
                  '')
              .trim();

      _currentStoreName =
          (widget.storeName ??
                  prefs.getString('current_store_name') ??
                  '')
              .trim();

      debugPrint('========================================');
      debugPrint('SYNC SCREEN');
      debugPrint('User Code  : $_currentUserCode');
      debugPrint('Store Code : $_currentStoreCode');
      debugPrint('Store Name : $_currentStoreName');
      debugPrint('========================================');

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Không đọc được User/Store context: $e');
    }
  }

  // ============================================================
  // Start Sync
  // ============================================================

  Future<void> _startSync() async {
    if (_isSyncing) return;

    if (_currentUserCode.isEmpty || _currentStoreCode.isEmpty) {
      setState(() {
        _statusText = 'Thiếu thông tin User hoặc Store.';
      });
      return;
    }

    setState(() {
      _isSyncing = true;
    
      _statusText = 'Đang đồng bộ dữ liệu lên Cloud...';
    });

    try {
      final synced =
          await FirebaseSyncService.instance
              .syncAll();

      if (!mounted) return;


      setState(() {
        _statusText = synced > 0
            ? 'Đồng bộ hoàn tất: $synced giao dịch.'
            : 'Không có giao dịch mới cần đồng bộ.';
      });

      debugPrint('========================================');
      debugPrint('SYNC SCREEN COMPLETED');
      debugPrint('Uploaded : $synced');
      debugPrint('========================================');

      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            storeName: _currentStoreName.isNotEmpty
                ? _currentStoreName
                : (_currentStoreCode.isNotEmpty
                    ? 'Cửa hàng $_currentStoreCode'
                    : 'Cửa hàng đã đồng bộ'),
            userCode: _currentUserCode,
            storeCode: _currentStoreCode,
          ),
        ),
      );
    } catch (e, s) {
      debugPrint('========================================');
      debugPrint('SYNC SCREEN ERROR');
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint('========================================');

      if (!mounted) return;

      setState(() {
        _statusText = 'Lỗi đồng bộ: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đồng bộ dữ liệu'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isSyncing)
                const CircularProgressIndicator()
              else
                const Icon(
                  Icons.cloud_sync,
                  size: 80,
                  color: Colors.blue,
                ),

              const SizedBox(height: 24),

              if (_currentUserCode.isNotEmpty)
                Text(
                  'User: $_currentUserCode',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),

              if (_currentStoreCode.isNotEmpty)
                Text(
                  'Store: $_currentStoreCode',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),

              const SizedBox(height: 12),

              Text(
                _statusText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 32),

              ElevatedButton(
                onPressed:
                    _isSyncing ? null : _startSync,
                child: const Text(
                  'BẮT ĐẦU ĐỒNG BỘ',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
