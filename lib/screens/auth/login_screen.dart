/// ------------------------------------------------------------
/// SellTrack
/// File: login_screen.dart
/// Module: Login
/// Purpose: User Login Screen
/// ------------------------------------------------------------

import 'package:flutter/material.dart';

import '../../database/database_helper.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../services/product_sync_service.dart';
import '../../services/store_master_sync_service.dart';
import '../../services/auth_session_service.dart';
import '../../services/user_session_service.dart';

import '../dashboard/dashboard_screen.dart';
import '../home/home_screen.dart';
import '../store/store_selection_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ============================================================
  // Controllers
  // ============================================================

  final TextEditingController _userController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  // ============================================================
  // Focus
  // ============================================================

  final FocusNode _userFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  // ============================================================
  // State
  // ============================================================

  bool _obscurePassword = true;
  bool _loading = false;

  // ============================================================
  // Dispose
  // ============================================================

  @override
  void dispose() {
    _userController.dispose();
    _passwordController.dispose();

    _userFocus.dispose();
    _passwordFocus.dispose();

    super.dispose();
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    final userCode =
        _userController.text.trim().toUpperCase();

    final password =
        _passwordController.text.trim();

    // ----------------------------------------------------------
    // Validate User Code
    // ----------------------------------------------------------

    if (userCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter User Code'),
        ),
      );
      return;
    }

    // ----------------------------------------------------------
    // Validate Password
    // ----------------------------------------------------------

    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter Password'),
        ),
      );
      return;
    }

    // ----------------------------------------------------------
    // Loading
    // ----------------------------------------------------------

    setState(() {
      _loading = true;
    });

    UserModel? user;

    try {
      // --------------------------------------------------------
      // Login bằng UserService
      // --------------------------------------------------------

      user = await UserService.instance.login(
        userCode: userCode,
        password: password,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed\n$e'),
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // Stop loading
    // ----------------------------------------------------------

    if (!mounted) return;

    setState(() {
      _loading = false;
    });

    // ----------------------------------------------------------
    // Login failed
    // ----------------------------------------------------------

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid User Code or Password',
          ),
        ),
      );

      return;
    }

    // ==========================================================
    // USER ĐÃ LOGIN THÀNH CÔNG
    // ==========================================================

    final role = user.role.trim().toUpperCase();

    final loggedUserCode =
        user.userCode.trim().toUpperCase();

    final storeCode =
        user.storeCode?.trim() ?? '';

    debugPrint('========================================');
    debugPrint('LOGIN SUCCESS');
    debugPrint('User Code : $loggedUserCode');
    debugPrint('Role      : $role');
    debugPrint('Store Code: $storeCode');
    debugPrint('Full Name : ${user.fullName}');
    debugPrint('========================================');
// ==========================================================
// ONE USER = ONE ACTIVE DEVICE
//
// Only PG accounts are controlled by the device session.
// CDS / ADMIN / MANAGER are not affected.
// ==========================================================

if (role == 'PG') {
  bool sessionClaimed = false;

  try {
    sessionClaimed =
        await UserSessionService.instance.claimSession(
      userCode: loggedUserCode,
    );
  } catch (e, s) {
    debugPrint('PG SESSION CHECK FAILED: $e');
    debugPrintStack(stackTrace: s);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Không thể kiểm tra trạng thái đăng nhập. '
          'Vui lòng kiểm tra Internet và thử lại.',
        ),
      ),
    );

    setState(() {
      _loading = false;
    });

    return;
  }

  if (!sessionClaimed) {
    if (!mounted) return;

    setState(() {
      _loading = false;
    });

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Tài khoản đang được sử dụng',
          ),
          content: const Text(
            'Tài khoản này hiện đang đăng nhập '
            'trên thiết bị khác.\n\n'
            'Vui lòng đăng xuất trên thiết bị hiện tại '
            'trước khi đăng nhập trên thiết bị này.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('ĐÃ HIỂU'),
            ),
          ],
        );
      },
    );

    return;
  }

  debugPrint(
    '✅ PG SESSION CLAIMED: '
    '$loggedUserCode',
  );
}
    // ==========================================================
    // CDS / ADMIN
    // ==========================================================

    if (role == 'CDS' || role == 'ADMIN') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            cdsCode: loggedUserCode,
          ),
        ),
      );

      return;
    }

    // ==========================================================
    // MANAGER (Đã sửa truyền tham số)
    // ==========================================================

    if (role == 'MANAGER') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StoreSelectionScreen(
            userCode: loggedUserCode,
            storeCode: storeCode,
          ),
        ),
      );

      return;
    }

    // ==========================================================
    // PG / SALES
    // ==========================================================

    // ----------------------------------------------------------
    // Store Master Sync: Firebase -> SQLite
    //
    // PG goes directly from LoginScreen to Home, so
    // StoreSelectionScreen is bypassed for PG.
    // Therefore Store Master MUST sync here before lookup.
    //
    // If Firebase is unavailable, keep using the previously
    // synced SQLite Store Master.
    // ----------------------------------------------------------

    try {
      debugPrint('========================================');
      debugPrint('PG STORE MASTER SYNC START');
      debugPrint('User       : $loggedUserCode');
      debugPrint('Store Code : $storeCode');

      final syncedStores =
          await StoreMasterSyncService.instance.syncStores();

      debugPrint(
        'PG STORE MASTER SYNC SUCCESS: '
        '$syncedStores stores',
      );

      debugPrint('========================================');
    } catch (e, s) {
      debugPrint('========================================');
      debugPrint('PG STORE MASTER SYNC SKIPPED');
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint('Using existing SQLite Store Master.');
      debugPrint('========================================');
    }

    // ----------------------------------------------------------
    // Sync Product Master từ Firebase về SQLite
    // ----------------------------------------------------------

    try {
      debugPrint('========================================');
      debugPrint('PG PRODUCT SYNC START');
      debugPrint('User       : $loggedUserCode');
      debugPrint('Store Code : $storeCode');

      final syncedProducts =
          await ProductSyncService.instance.downloadProducts();

      debugPrint(
        'PG PRODUCT SYNC SUCCESS: $syncedProducts products',
      );

      debugPrint('========================================');
    } catch (e, s) {
      debugPrint('========================================');
      debugPrint('PG PRODUCT SYNC FAILED');
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      debugPrint('========================================');
    }

    // ----------------------------------------------------------
    // Lấy Store Name từ SQLite
    // ----------------------------------------------------------

    String? displayStoreName;

    try {
      if (storeCode.isNotEmpty) {
        final storeData =
            await DatabaseHelper.instance
                .getStoreByCode(storeCode)
                .timeout(
                  const Duration(seconds: 2),
                );

        if (storeData != null) {
          final dbStoreName =
              storeData['store_name']
                  ?.toString()
                  .trim();

          if (dbStoreName != null &&
              dbStoreName.isNotEmpty) {
            displayStoreName = dbStoreName;
          }
        }
      }
    } catch (e, s) {
      debugPrint(
        'Lỗi tra cứu tên cửa hàng: $e',
      );
      debugPrintStack(stackTrace: s);
    }

    // ----------------------------------------------------------
    // Store Master is required for PG Home.
    // Never generate a fake name from store_code.
    // ----------------------------------------------------------

    if (displayStoreName == null ||
        displayStoreName.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không tìm thấy tên cửa hàng trong Store Master.',
          ),
        ),
      );

      return;
    }

    if (!mounted) return;

    // ==========================================================
    // PG -> HOME
    // ==========================================================

    // ==========================================================
    // PERSIST PG SESSION
    //
    // This prevents an unnecessary Login screen after the phone
    // is put in background, Home is pressed, or a phone call
    // temporarily interrupts the app.
    // ==========================================================
    try {
      await AuthSessionService.instance.savePgSession(
        userCode: loggedUserCode,
        role: role,
        storeCode: storeCode,
        storeName: displayStoreName!,
      );
    } catch (e, s) {
      debugPrint('PG SESSION SAVE FAILED: $e');
      debugPrintStack(stackTrace: s);
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          storeName: displayStoreName!,
          userCode: loggedUserCode,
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
    final keyboardVisible =
        MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: true,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
       centerTitle: true,
  title: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(
        'assets/icon/app_icon.png',
        width: 177,
        height: 179,
        fit: BoxFit.contain,
      ),
      const SizedBox(width: 10),
      const Text(
        '',
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
),
      // ========================================================
      // BODY
      // ========================================================

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,

              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: keyboardVisible
                    ? 20
                    : constraints.maxHeight * 0.18,
                bottom: 24,
              ),

              child: AnimatedContainer(
                duration:
                    const Duration(milliseconds: 250),
                curve: Curves.easeOut,

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,

                  children: [
                    // ==================================================
                    // TITLE
                    // ==================================================

                    const Text(
                      'Welcome to SellTrack',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ==================================================
                    // USER CODE
                    // ==================================================

                    TextField(
                      controller: _userController,
                      focusNode: _userFocus,
                      textInputAction:
                          TextInputAction.next,
                      textCapitalization:
                          TextCapitalization.characters,

                      onSubmitted: (_) {
                        FocusScope.of(context)
                            .requestFocus(
                          _passwordFocus,
                        );
                      },

                      decoration:
                          const InputDecoration(
                        labelText: 'User Code',
                        hintText:
                            'Example : PG...',
                        border:
                            OutlineInputBorder(),
                        prefixIcon:
                            Icon(Icons.badge),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ==================================================
                    // PASSWORD
                    // ==================================================

                    TextField(
                      controller:
                          _passwordController,
                      focusNode: _passwordFocus,
                      obscureText:
                          _obscurePassword,
                      textInputAction:
                          TextInputAction.done,

                      onSubmitted: (_) {
                        _login();
                      },

                      decoration:
                          InputDecoration(
                        labelText: 'Password',
                        border:
                            const OutlineInputBorder(),

                        prefixIcon:
                            const Icon(
                          Icons.lock,
                        ),

                        suffixIcon:
                            IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons
                                    .visibility_off,
                          ),

                          onPressed: () {
                            setState(() {
                              _obscurePassword =
                                  !_obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ==================================================
                    // LOGIN BUTTON
                    // ==================================================

                    SizedBox(
                      height: 52,

                      child: ElevatedButton(
                        onPressed:
                            _loading
                                ? null
                                : _login,

                        child: _loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color:
                                      Colors.white,
                                ),
                              )
                            : const Text(
                                'LOGIN',
                                style:
                                    TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),
                      ),
                    ),

                    // ==================================================
                    // FOOTER
                    // ==================================================

                    if (!keyboardVisible) ...[
                      const SizedBox(height: 50),

                      const Text(
                        'SellTrack V0.3',
                        textAlign:
                            TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Designed & Developed by Quân Trần',
                        textAlign:
                            TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}