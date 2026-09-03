import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'database/database_helper.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'services/auth_session_service.dart';
import 'services/user_seed_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final stopwatch = Stopwatch()..start();

  // ============================================================
  // SQLITE INITIALIZATION
  // ============================================================
  //
  // Android / iOS / Desktop:
  //   Use normal sqflite factory.
  //
  // Chrome / Web:
  //   Use sqflite_common_ffi_web factory.
  //
  // IMPORTANT:
  // This MUST happen BEFORE DatabaseHelper.instance.database
  // is called anywhere in the application.
  // ============================================================

  try {
    if (kIsWeb) {
      // --------------------------------------------------------
      // WEB
      // --------------------------------------------------------
      databaseFactory = databaseFactoryFfiWeb;

      debugPrint('🌐 SQLite Web Factory Ready');
    } else {
      // --------------------------------------------------------
      // MOBILE / DESKTOP
      // --------------------------------------------------------
      sqfliteFfiInit();

      debugPrint('💾 SQLite FFI Ready');
    }
  } catch (e, s) {
    debugPrint('❌ SQLite Factory Error: $e');
    debugPrintStack(stackTrace: s);
  }

  // ============================================================
  // Firebase
  // ============================================================

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('🔥 Firebase Ready');
  } catch (e, s) {
    debugPrint('❌ Firebase Error: $e');
    debugPrintStack(stackTrace: s);
  }

  // ============================================================
  // RESTORE PG SESSION
  //
  // If Android/iOS temporarily suspends or kills the Flutter
  // process, restore the PG session instead of showing Login.
  // Explicit Đăng xuất is the normal way to clear it.
  // ============================================================

  Map<String, String>? pgSession;

  try {
    pgSession = await AuthSessionService.instance.getPgSession();
  } catch (e, s) {
    debugPrint('❌ Session Restore Error: $e');
    debugPrintStack(stackTrace: s);
  }

  // ============================================================
  // SHOW UI
  // ============================================================

  if (pgSession != null) {
    runApp(
      MyApp(
        home: HomeScreen(
          storeName: pgSession['storeName']!,
          userCode: pgSession['userCode']!,
          storeCode: pgSession['storeCode']!,
        ),
      ),
    );
  } else {
    runApp(
      const MyApp(
        home: LoginScreen(),
      ),
    );
  }

  // ============================================================
  // BACKGROUND INITIALIZATION
  // ============================================================

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    stopwatch.stop();

    log(
      '🚀 First Frame: '
      '${stopwatch.elapsedMilliseconds} ms',
    );

    // ----------------------------------------------------------
    // SQLite Database
    // ----------------------------------------------------------

    try {
      await DatabaseHelper.instance.database;

      debugPrint('💾 Database Ready');
    } catch (e, s) {
      debugPrint('❌ Database Error: $e');
      debugPrintStack(stackTrace: s);
    }

    // ----------------------------------------------------------
    // Seed Default Users
    // ----------------------------------------------------------

    try {
      await UserSeedService.instance.seedUsers();

      debugPrint('👤 Default Users Seeded');
    } catch (e, s) {
      debugPrint('❌ User Seed Error: $e');
      debugPrintStack(stackTrace: s);
    }
  });
}

// ================================================================
// APP
// ================================================================

class MyApp extends StatelessWidget {
  final Widget home;

  const MyApp({
    super.key,
    required this.home,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MT Selltrack Beta',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: home,
    );
  }
}