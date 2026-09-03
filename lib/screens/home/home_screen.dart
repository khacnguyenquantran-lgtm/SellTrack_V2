/*
==========================================
SellTrack V1
File : home_screen.dart
Version : 2.7
Status : Home KPI Connected
Author : OpenAI + Quân
==========================================
*/

import 'package:flutter/material.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:selltrack/screens/notification/notification_screen.dart';
import '../report/daily_report_screen.dart';
import '../scan/scan_screen.dart';
import '../../inventory/inventory_scan_screen.dart';
import '../../services/home/home_kpi_model.dart';
import 'unsold_sku_screen.dart';
import '../../services/home/home_kpi_service.dart';
import '../../database/database_helper.dart';
import '../../database/tables.dart';
import '../../services/auth_session_service.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String storeName;
  final String userCode;
  final String storeCode;

  const HomeScreen({
    super.key,
    required this.storeName,
    required this.userCode,
    required this.storeCode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<_HomeTodayCardState> _homeTodayCardKey =
      GlobalKey<_HomeTodayCardState>();

  late Future<bool> _unreportedFuture;

  @override
  void initState() {
    super.initState();
    _loadUnreported();
  }

  void _loadUnreported() {
    _unreportedFuture = _hasUnreportedSales();
  }

  Future<bool> _hasUnreportedSales() async {
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    final result = await db.rawQuery(
      '''
      SELECT COUNT(DISTINCT barcode) AS count
      FROM ${DBTables.salesTransaction}
      WHERE txn_datetime >= ?
        AND txn_datetime < ?
        AND UPPER(TRIM(user_code)) = ?
        AND UPPER(TRIM(store_code)) = ?
        AND report_status = 0
      ''',
      [
        start.toIso8601String(),
        end.toIso8601String(),
        widget.userCode.trim().toUpperCase(),
        widget.storeCode.trim().toUpperCase(),
      ],
    );

    final count = (result.first['count'] as num?)?.toInt() ?? 0;
    return count > 0;
  }

  Future<void> _refreshHome() async {
    if (!mounted) return;
    await _homeTodayCardKey.currentState?.reloadKpi();
    if (!mounted) return;
    setState(_loadUnreported);
    await _unreportedFuture;
  }

  Future<void> _openDailyReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DailyReportScreen(
          userCode: widget.userCode,
          storeCode: widget.storeCode,
        ),
      ),
    );

    if (!mounted) return;

    // Reload Home KPI and the unreported warning immediately
    // after returning from Daily Report / Submit Report.
    await _refreshHome();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      body: SafeArea(
        child: Column(
          children: [
            HomeHeaderSection(
              storeName: widget.storeName,
              userCode: widget.userCode,
              hasUnreportedSales: _hasUnreportedSales,  // Truyền hàm vào đây
              onOpenDailyReport: _openDailyReport,      // Truyền hàm vào đây
            ),

            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const SizedBox(height: 8),

                    HomeTodayCard(
                      key: _homeTodayCardKey,
                      scrollController: _scrollController,
                      userCode: widget.userCode,
                      storeCode: widget.storeCode,
                    ),

                    const SizedBox(height: 10),

                    _UnreportedSubmitReminder(
                      future: _unreportedFuture,
                      onTap: _openDailyReport,
                    ),

                    const SizedBox(height: 20),

                    HomeQuickMenuGrid(
                      userCode: widget.userCode,
                      storeCode: widget.storeCode,
                      onOpenDailyReport: _openDailyReport,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// HEADER SECTION
// ============================================================

class HomeHeaderSection extends StatefulWidget {
  final String storeName;
  final String userCode;
  final Future<bool> Function() hasUnreportedSales; // Thêm dòng này
  final VoidCallback onOpenDailyReport;             // Thêm dòng này

  const HomeHeaderSection({
    super.key,
    required this.storeName,
    required this.userCode,
    required this.hasUnreportedSales,                // Thêm dòng này
    required this.onOpenDailyReport,                // Thêm dòng này
  });

  @override
  State<HomeHeaderSection> createState() => _HomeHeaderSectionState();
}

class _HomeHeaderSectionState extends State<HomeHeaderSection>
    with SingleTickerProviderStateMixin {
  String _displayName = '';
  String? _avatarUrl;
  String? _avatarData;
  bool _loadingUser = true;

  // Bell animation: one quick shake every 10 seconds.
  Timer? _notificationShakeTimer;
  late final AnimationController _notificationShakeController;

  @override
  void initState() {
    super.initState();
    _loadUser();

    _notificationShakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    _notificationShakeTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) {
        if (!mounted) return;
        _notificationShakeController.forward(from: 0);
      },
    );
  }

  Future<void> _loadUser() async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('user_code', isEqualTo: widget.userCode)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final data = query.docs.first.data();

        if (!mounted) return;

        setState(() {
          _displayName =
              (data['full_name'] ?? widget.userCode).toString();
          _avatarUrl = data['avatar_url']?.toString();
          _avatarData = data['avatar_data']?.toString();
          _loadingUser = false;
        });
      } else if (mounted) {
        setState(() {
          _displayName = widget.userCode;
          _loadingUser = false;
        });
      }
    } catch (e) {
      debugPrint('Home user load error: $e');

      if (!mounted) return;

      setState(() {
        _displayName = widget.userCode;
        _loadingUser = false;
      });
    }
  }

  Future<void> _showAvatarDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _avatarPreview(radius: 52),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await _updateAvatar();
                  },
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('UPDATE AVATAR'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1565C0),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _avatarPreview({double radius = 24}) {
    if (_avatarData != null && _avatarData!.isNotEmpty) {
      try {
        return CircleAvatar(
          radius: radius,
          backgroundImage: MemoryImage(base64Decode(_avatarData!)),
          backgroundColor: Colors.white24,
        );
      } catch (_) {}
    }

    if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(_avatarUrl!),
        backgroundColor: Colors.white24,
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withValues(alpha: 0.15),
      child: Icon(
        Icons.badge_outlined,
        color: Colors.white,
        size: radius * 1.05,
      ),
    );
  }

  Future<void> _updateAvatar() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 55,
        maxWidth: 400,
        maxHeight: 400,
      );

      if (picked == null) return;

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đang cập nhật avatar...')),
      );

      final bytes = await File(picked.path).readAsBytes();
      final avatarData = base64Encode(bytes);

      // Keep the avatar small enough for a Firestore document.
      if (avatarData.length > 700000) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ảnh quá lớn, vui lòng chọn ảnh khác.'),
          ),
        );
        return;
      }

      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('user_code', isEqualTo: widget.userCode)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        throw Exception('Không tìm thấy user ${widget.userCode}');
      }

      await query.docs.first.reference.update({
        'avatar_data': avatarData,
      });

      if (!mounted) return;

      setState(() {
        _avatarData = avatarData;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật avatar')),
      );
    } catch (e) {
      debugPrint('Avatar update error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể cập nhật avatar'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _notificationShakeTimer?.cancel();
    _notificationShakeController.dispose();
    super.dispose();
  }

  Widget _buildHeaderAvatar() {
    if (_avatarData != null && _avatarData!.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(_avatarData!),
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }

    if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      return Image.network(
        _avatarUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.badge_outlined,
          color: Colors.white,
          size: 32,
        ),
      );
    }

    return const Icon(
      Icons.badge_outlined,
      color: Colors.white,
      size: 34,
    );
  }
Widget _buildNotificationButton(BuildContext context) {
  return StreamBuilder<List<NotificationItem>>(
    stream: NotificationService()
        .watchNotifications(widget.userCode),
    builder: (context, snapshot) {
      final notifications = snapshot.data ?? [];

      final unreadCount = notifications
          .where(
            (notification) =>
                !notification.isReadBy(widget.userCode),
          )
          .length;

      return Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _notificationShakeController,
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationScreen(
                        userCode: widget.userCode,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                ),
              ),
              builder: (context, child) {
                // Quick bell shake:
                // center -> right -> left -> right -> center.
                final t = _notificationShakeController.value;

                double angle;
                if (t < 0.25) {
                  angle = Tween<double>(
                    begin: 0.0,
                    end: 0.16,
                  ).transform(t / 0.25);
                } else if (t < 0.50) {
                  angle = Tween<double>(
                    begin: 0.16,
                    end: -0.16,
                  ).transform((t - 0.25) / 0.25);
                } else if (t < 0.75) {
                  angle = Tween<double>(
                    begin: -0.16,
                    end: 0.12,
                  ).transform((t - 0.50) / 0.25);
                } else {
                  angle = Tween<double>(
                    begin: 0.12,
                    end: 0.0,
                  ).transform((t - 0.75) / 0.25);
                }

                return Transform.rotate(
                  angle: angle,
                  alignment: Alignment.topCenter,
                  child: child,
                );
              },
            ),
            if (unreadCount > 0)
              Positioned(
                right: 5,
                top: 4,
                child: Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    unreadCount > 9
                        ? '9+'
                        : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
  Future<void> _logout() async {
    // ==========================================================
    // IMPORTANT: PG MUST SUBMIT SALES BEFORE LOGOUT
    //
    // Sales are stored locally first. If there is still any
    // transaction for this user/store with report_status = 0,
    // logout is blocked so the PG cannot accidentally leave
    // unsubmitted sales behind on the device.
    // ==========================================================
    try {
      final hasUnreported = await widget.hasUnreportedSales();

      if (hasUnreported) {
        if (!mounted) return;

        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                  ),
                  SizedBox(width: 10),
                  Text('Chưa thể đăng xuất'),
                ],
              ),
              content: const Text(
                'Bạn còn dữ liệu bán hàng chưa báo cáo.\n\n'
                'Vui lòng vào Báo cáo và bấm SUBMIT trước khi đăng xuất.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('ĐÓNG'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    widget.onOpenDailyReport();
                  },
                  child: const Text('BÁO CÁO NGAY'),
                ),
              ],
            );
          },
        );

        return;
      }
    } catch (e, s) {
      // Do not silently logout if the local sales state cannot
      // be checked. This protects unsent sales from being lost.
      debugPrint('LOGOUT CHECK UNREPORTED SALES ERROR: $e');
      debugPrintStack(stackTrace: s);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Không thể đăng xuất'),
            content: const Text(
              'Không thể kiểm tra dữ liệu bán hàng chưa báo cáo.\n\n'
              'Vui lòng kiểm tra kết nối/dữ liệu và thử lại.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('ĐÓNG'),
              ),
            ],
          );
        },
      );

      return;
    }

    // Only show the normal confirmation after there is no
    // unsubmitted sales data left for this user/store.
    if (!mounted) return;

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Đăng xuất'),
          content: const Text(
            'Bạn có chắc muốn đăng xuất khỏi MT SellTrack?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('HỦY'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('ĐĂNG XUẤT'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await AuthSessionService.instance.clearSession();
    } catch (e, s) {
      debugPrint('LOGOUT SESSION CLEAR ERROR: $e');
      debugPrintStack(stackTrace: s);
    }

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Widget _buildAccountMenu(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: PopupMenuButton<String>(
        tooltip: 'Tài khoản',
        icon: const Icon(
          Icons.more_vert,
          color: Colors.white,
        ),
        color: Colors.white,
        onSelected: (value) {
          if (value == 'logout') {
            _logout();
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem<String>(
            value: 'logout',
            child: Row(
              children: [
                Icon(
                  Icons.logout,
                  color: Color(0xff1565C0),
                ),
                SizedBox(width: 12),
                Text('Đăng xuất'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = _loadingUser
        ? widget.userCode
        : (_displayName.isNotEmpty ? _displayName : widget.userCode);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
      decoration: const BoxDecoration(
        color: Color(0xff1565C0),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _showAvatarDialog,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildHeaderAvatar(),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ),
            _buildNotificationButton(context),
            const SizedBox(width: 8),
            _buildAccountMenu(context),
            
            ],
          ),

          const SizedBox(height: 24),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: Colors.blue.shade700,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Cửa hàng hiện tại",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        widget.storeName.isNotEmpty
                            ? widget.storeName
                            : "Chưa chọn cửa hàng",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// TODAY KPI CARD
// ============================================================

class HomeTodayCard extends StatefulWidget {
  final ScrollController scrollController;
  final String userCode;
  final String storeCode;

  const HomeTodayCard({
    super.key,
    required this.scrollController,
    required this.userCode,
    required this.storeCode,
  });

  @override
  State<HomeTodayCard> createState() =>
      _HomeTodayCardState();
}

class _HomeTodayCardState
    extends State<HomeTodayCard> {
  late Future<HomeKpiModel> _kpiFuture;

  @override
  void initState() {
    super.initState();

    _loadKpi();
  }

  // ==========================================================
  // LOAD KPI
  // ==========================================================

  Future<void> reloadKpi() async {
    if (!mounted) return;

    final future =
        HomeKpiService.instance.getHomeKpi(
      userCode: widget.userCode,
      storeCode: widget.storeCode,
    );

    setState(() {
      _kpiFuture = future;
    });

    await future;
  }

  void _loadKpi() {
    _kpiFuture =
        HomeKpiService.instance.getHomeKpi(
      userCode: widget.userCode,
      storeCode: widget.storeCode,
    );
  }

  // ==========================================================
  // USER / STORE CHANGED
  // ==========================================================

  @override
  void didUpdateWidget(
    covariant HomeTodayCard oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.userCode != widget.userCode ||
        oldWidget.storeCode != widget.storeCode) {
      setState(() {
        _loadKpi();
      });
    }
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HomeKpiModel>(
      future: _kpiFuture,
      builder: (context, snapshot) {
        // ======================================================
        // LOADING
        // ======================================================

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return _buildLoadingCard();
        }

        // ======================================================
        // ERROR
        // ======================================================

        if (snapshot.hasError) {
          debugPrint(
            'Home KPI Error: ${snapshot.error}',
          );

          return _buildErrorCard();
        }

        // ======================================================
        // NO DATA
        // ======================================================

        if (!snapshot.hasData) {
          return _buildEmptyCard();
        }

        final kpi = snapshot.data!;

        // ======================================================
        // KPI READY
        // ======================================================

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                // ==================================================
                // TITLE
                // ==================================================

                const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    "MỤC TIÊU HÔM NAY",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff1565C0),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ==================================================
                // 1. CẦN BÁN
                // ==================================================

                MagnifyingGoalCard(
                  scrollController:
                      widget.scrollController,
                  child: _HomeGoalCard(
                    icon: Icons.gps_fixed,
                    iconColor: Colors.green,
                    backgroundColor:
                        const Color(0xffF1FAF3),
                    title: "1. CẦN BÁN",
                    description:
                        "Để đạt mục tiêu tháng",
                    value: _formatMoney(
                      kpi.todayRequiredSales,
                    ),
                    footer:
                        "Còn ${kpi.remainingWorkingDays} ngày làm việc",
                        // DATA THẬT
                        todaySales: kpi.todaySales,
                        todayRequired: kpi.todayRequiredSales,
                  ),
                ),

                const SizedBox(height: 14),

                // ==================================================
                // 2. BRAND FOCUS
                // ==================================================

                MagnifyingGoalCard(
                  scrollController:
                      widget.scrollController,
                  child: _HomeGoalCard(
                    icon: Icons.star_border,
                    iconColor: Colors.orange,
                    backgroundColor:
                        const Color(0xfffffaf2),
                    title: "2. Brand focus",
                    description:
                        "Để đạt mục tiêu Brand Focus tháng",
                    value: _formatMoney(
                      kpi.todayRequiredBrandFocus,
                    ),
                    footer:
                        "Còn ${kpi.remainingWorkingDays} ngày làm việc",
                        // DATA THẬT
                        todaySales: kpi.todayBrandFocus,
                         todayRequired: kpi.todayRequiredBrandFocus,
                    ),
                  ),

                const SizedBox(height: 14),

                // ==================================================
                // ==================================================
                // 3. DANH MỤC CHƯA PHÁT SINH
                // ==================================================
                MagnifyingGoalCard(
                  scrollController: widget.scrollController,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UnsoldSkuScreen(
                            items: kpi.unsoldSkus,
                          ),
                        ),
                      );
                    },
                    child: _HomeGoalCard(
                      icon: Icons.shopping_cart_outlined,
                      iconColor: Colors.pink,
                      backgroundColor: const Color(0xfffff5f8),
                      title: "3. DANH MỤC CHƯA PHÁT SINH",
                      description: "Danh mục chưa có doanh số",
                      value: kpi.unsoldSku.toString(),
                      valueSuffix: " Danh mục",
                      footer: kpi.unsoldSku > 0
                          ? "Chạm để xem danh sách SKU"
                          : "Tất cả SKU đã phát sinh bán",
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // LOADING CARD
  // ============================================================

  Widget _buildLoadingCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                "MỤC TIÊU HÔM NAY",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff1565C0),
                ),
              ),
            ),

            SizedBox(height: 18),

            Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: CircularProgressIndicator(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ERROR CARD
  // ============================================================

  Widget _buildErrorCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              "MỤC TIÊU HÔM NAY",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xff1565C0),
              ),
            ),

            SizedBox(height: 18),

            Center(
              child: Text(
                "Không thể tải dữ liệu KPI",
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

  // ============================================================
  // EMPTY CARD
  // ============================================================

  Widget _buildEmptyCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Padding(
        padding: EdgeInsets.all(18),
        child: Center(
          child: Text(
            "Chưa có dữ liệu KPI",
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MONEY FORMAT
  //
  // Example:
  //
  // 9022222
  // ->
  // 9,022,222 đ
  // ============================================================

  String _formatMoney(double value) {
    final rounded = value.round();

    final text = rounded.toString();

    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      final position = text.length - i;

      buffer.write(text[i]);

      if (position > 1 &&
          position % 3 == 1) {
        buffer.write(',');
      }
    }

    return "${buffer.toString()} đ";
  }
}

// ============================================================
// MAGNIFYING EFFECT WRAPPER
// ============================================================

class MagnifyingGoalCard extends StatefulWidget {
  final Widget child;
  final ScrollController scrollController;

  const MagnifyingGoalCard({
    super.key,
    required this.child,
    required this.scrollController,
  });

  @override
  State<MagnifyingGoalCard> createState() =>
      _MagnifyingGoalCardState();
}

class _MagnifyingGoalCardState
    extends State<MagnifyingGoalCard> {
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();

    widget.scrollController
        .addListener(_updateScale);

    WidgetsBinding.instance
        .addPostFrameCallback(
      (_) => _updateScale(),
    );
  }

  @override
  void dispose() {
    widget.scrollController
        .removeListener(_updateScale);

    super.dispose();
  }

  void _updateScale() {
    if (!mounted) return;

    final renderBox =
        context.findRenderObject() as RenderBox?;

    if (renderBox == null ||
        !renderBox.attached) {
      return;
    }

    final cardCenterY =
        renderBox.localToGlobal(
              Offset.zero,
            ).dy +
            renderBox.size.height / 2;

    final screenCenterY =
        MediaQuery.of(context).size.height / 2;

    final distance =
        (cardCenterY - screenCenterY).abs();

    const maxDistance = 250.0;

    double newScale = 1.0;

    if (distance < maxDistance) {
      newScale =
          1.0 +
          (0.15 *
              (1.0 -
                  (distance / maxDistance)));
    }

    if ((_scale - newScale).abs() > 0.001) {
      setState(() {
        _scale = newScale;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: _scale,
      alignment: Alignment.center,
      child: widget.child,
    );
  }
}

// ============================================================
// GOAL CARD UI
// ============================================================

class _HomeGoalCard extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;

  final String title;
  final String description;
  final String value;

  final String? valueSuffix;
  final String footer;

  // ============================================================
  // TODAY STATUS DATA
  // ============================================================

  final double? todaySales;
  final double? todayRequired;

  const _HomeGoalCard({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.title,
    required this.description,
    required this.value,
    this.valueSuffix,
    required this.footer,
    this.todaySales,
    this.todayRequired,
  });

  @override
  State<_HomeGoalCard> createState() =>
      _HomeGoalCardState();
}

class _HomeGoalCardState
    extends State<_HomeGoalCard>
    with SingleTickerProviderStateMixin {

  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 900,
      ),
    );

    _startAnimationIfNeeded();
  }

  void _startAnimationIfNeeded() {
    if (_isBelowTarget) {
      _animationController.repeat(
        reverse: true,
      );
    }
  }

  bool get _hasStatusData =>
      widget.todaySales != null &&
      widget.todayRequired != null;

  bool get _isBelowTarget {
    if (!_hasStatusData) {
      return false;
    }

    return widget.todaySales! <
        widget.todayRequired!;
  }

  bool get _isAchieved {
    if (!_hasStatusData) {
      return false;
    }

    return widget.todaySales! >=
        widget.todayRequired!;
  }

  bool get _isExceeded {
    if (!_hasStatusData) {
      return false;
    }

    return widget.todaySales! >
        widget.todayRequired!;
  }

  @override
  void didUpdateWidget(
    covariant _HomeGoalCard oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (_isBelowTarget) {
      if (!_animationController.isAnimating) {
        _animationController.repeat(
          reverse: true,
        );
      }
    } else {
      _animationController.stop();
      _animationController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ============================================================
  // STATUS
  // ============================================================

  String? get _statusText {
    if (!_hasStatusData) {
      return null;
    }

    if (_isExceeded) {
      return "Giỏi quá! Đã vượt chỉ tiêu ngày!";
    }

    if (_isAchieved) {
      return "YEAH!";
    }

    return "Cố lên!";
  }

  IconData? get _statusIcon {
    if (!_hasStatusData) {
      return null;
    }

    if (_isExceeded) {
      return Icons.emoji_events_rounded;
    }

    if (_isAchieved) {
      return Icons.celebration_rounded;
    }

    return Icons.campaign_rounded;
  }

  Color get _statusColor {
    if (_isExceeded) {
      return Colors.green;
    }

    if (_isAchieved) {
      return Colors.blue;
    }

    return widget.iconColor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.iconColor.withValues(
            alpha: 0.10,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center,
        children: [

          // ==================================================
          // MAIN ICON
          // ==================================================

          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: widget.iconColor.withValues(
                alpha: 0.10,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.icon,
              color: widget.iconColor,
              size: 24,
            ),
          ),

          const SizedBox(width: 14),

          // ==================================================
          // CONTENT
          // ==================================================

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Text(
                  widget.title,
                  style: TextStyle(
                    color: widget.iconColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  widget.description,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 6),

                // ==================================================
                // TODAY REQUIRED
                // ==================================================

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.baseline,
                  textBaseline:
                      TextBaseline.alphabetic,
                  children: [
                    Text(
                      widget.value,
                      style: TextStyle(
                        color: widget.iconColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (widget.valueSuffix != null)
                      Text(
                        widget.valueSuffix!,
                        style: TextStyle(
                          color:
                              Colors.grey.shade700,
                          fontSize: 29,
                        ),
                      ),
                  ],
                ),

                // ==================================================
                // TODAY SALES
                // ==================================================

                if (_hasStatusData) ...[
                  const SizedBox(height: 2),

                  Text(
                    "Hôm nay: ${_formatMoney(widget.todaySales!)}",
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],

                const SizedBox(height: 2),

                // ==================================================
                // FOOTER
                // ==================================================

                Text(
                  widget.footer,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),

                // ==================================================
                // MOTIVATION
                // ==================================================

                if (_statusText != null) ...[
                  const SizedBox(height: 3),

                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (
                      context,
                      child,
                    ) {
                      final opacity =
                          _isBelowTarget
                              ? 0.45 +
                                  (_animationController
                                          .value *
                                      0.55)
                              : 1.0;

                      return Opacity(
                        opacity: opacity,
                        child: Row(
                          mainAxisSize:
                              MainAxisSize.min,
                          children: [
                            Icon(
                              _statusIcon,
                              color: _statusColor,
                              size: 25,
                            ),
                            const SizedBox(
                              width: 4,
                            ),
                            Text(
                              _statusText!,
                              style: TextStyle(
                                color: _statusColor,
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MONEY FORMAT
  // ============================================================

  String _formatMoney(double value) {
    final rounded = value.round();

    final text = rounded.toString();

    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      final position =
          text.length - i;

      buffer.write(text[i]);

      if (position > 1 &&
          position % 3 == 1) {
        buffer.write(',');
      }
    }

    return '${buffer.toString()} đ';
  }
}

// ============================================================
// UNREPORTED SUBMIT REMINDER
// ============================================================

class _UnreportedSubmitReminder extends StatelessWidget {
  final Future<bool> future;
  final VoidCallback onTap;

  const _UnreportedSubmitReminder({
    required this.future,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }

        if (snapshot.hasError || snapshot.data != true) {
          return const SizedBox.shrink();
        }

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 4,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 26,
                  color: Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bạn còn sản phẩm chưa báo cáo',
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Colors.grey.shade500,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// QUICK MENU & UPLOAD
// ============================================================

class HomeQuickMenuGrid
    extends StatelessWidget {
  final String userCode;
  final String storeCode;
  final Future<void> Function() onOpenDailyReport;

  const HomeQuickMenuGrid({
    super.key,
    required this.userCode,
    required this.storeCode,
    required this.onOpenDailyReport,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.78,
      children: [
        // ==================================================
        // SCAN
        // ==================================================

        HomeMenuItem(
          title: "Scan bán hàng",
          icon: Icons.qr_code_scanner,
          color: Colors.blue,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScanScreen(
                  userCode: userCode,
                  storeCode: storeCode,
                ),
              ),
            );
          },
        ),

        // ==================================================
        // REPORT
        // ==================================================

        HomeMenuItem(
          title: "Báo cáo",
          icon: Icons.bar_chart,
          color: Colors.green,
          onTap: onOpenDailyReport,
        ),

        // ==================================================
        // INVENTORY
        // ==================================================

        HomeMenuItem(
          title: "Tồn kho",
          icon: Icons.inventory,
          color: Colors.orange,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    InventoryScanScreen(
                  userCode: userCode,
                  storeCode: storeCode,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ============================================================
// HOME MENU ITEM
// ============================================================

class HomeMenuItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const HomeMenuItem({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(20),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 12,
          ),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor:
                    color.withValues(
                  alpha: 0.12,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 32,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                title,
                textAlign:
                    TextAlign.center,
                style: const TextStyle(
                  fontWeight:
                      FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
