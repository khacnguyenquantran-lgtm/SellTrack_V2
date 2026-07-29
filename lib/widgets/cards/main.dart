import 'dart:developer';

import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'screens/auth/login_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Đo thời gian khởi động ứng dụng
  final stopwatch = Stopwatch()..start();

  runApp(const MyApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    stopwatch.stop();
    log('🚀 First Frame: ${stopwatch.elapsedMilliseconds} ms');
  });

  // Khởi tạo Database sau khi UI hiển thị
  Future.microtask(() async {
    try {
      await DatabaseHelper.instance.database;
      debugPrint('✅ Database Ready');
    } catch (e, s) {
      debugPrint('❌ Database Error: $e');
      debugPrintStack(stackTrace: s);
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SellTrack',
      debugShowCheckedModeBanner: false,

      // Theme của toàn bộ ứng dụng
      theme: AppTheme.lightTheme,

      // Màn hình khởi động
      home: const LoginScreen(),
    );
  }
}