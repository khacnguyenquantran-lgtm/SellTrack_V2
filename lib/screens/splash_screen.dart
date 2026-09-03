/// ------------------------------------------------------------
/// SellTrack
/// File: splash_screen.dart
/// Module: Auth / Core
/// Purpose: Splash Screen with session check and routing
/// Database Schema Version: 4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    // Giả lập thời gian chờ load tài nguyên / kiểm tra local storage
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // TODO: Thay thế bằng logic kiểm tra token thực tế của bạn sau này.
    // Tạm thời điều hướng thẳng vào màn hình báo cáo hằng ngày để kiểm thử giao diện.
    Navigator.pushReplacementNamed(context, '/daily_report');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF1565C0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.store,
              size: 80,
              color: Colors.white,
            ),
            SizedBox(height: 16),
            Text(
              'SELLTRACK',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Version 0.1.0',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}