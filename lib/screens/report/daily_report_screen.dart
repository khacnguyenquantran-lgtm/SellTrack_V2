/// ------------------------------------------------------------
/// SellTrack
/// File: daily_report_screen.dart
/// Module: Report
/// Purpose: Daily Report Screen with CustomScrollView & Slivers
/// Database Schema Version: V4
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'dart:math';
import 'package:flutter/material.dart';

import '../../repositories/daily_report_repository.dart';
import '../../services/transaction_service.dart';
import '../../services/firebase_sync_service.dart';
import 'report_data.dart';
import 'report_product_list.dart';
import 'report_summary_card.dart';

class DailyReportScreen extends StatefulWidget {
  final String userCode;
  final String storeCode;

  const DailyReportScreen({
    super.key,
    required this.userCode,
    required this.storeCode,
  });

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  final DailyReportRepository repository = DailyReportRepository();

  late Future<ReportData> reportFuture;
  late Future<int> pendingReportFuture;

  @override
  void initState() {
    super.initState();
    reportFuture = repository.getTodayReport(
      userCode: widget.userCode,
      storeCode: widget.storeCode,
    );
    pendingReportFuture = _getPendingReportCount();
  }

  Future<int> _getPendingReportCount() {
    return TransactionService.instance.getPendingReportCount(
      userCode: widget.userCode,
      storeCode: widget.storeCode,
    );
  }

  Future<void> _handleRefresh() async {
    setState(() {
      reportFuture = repository.getTodayReport(
        userCode: widget.userCode,
        storeCode: widget.storeCode,
      );
      pendingReportFuture = _getPendingReportCount();
    });

    await Future.wait([
      reportFuture,
      pendingReportFuture,
    ]);
  }

  Future<void> _submitReport() async {
    try {
      // ==========================================================
      // 1. SUBMIT REPORT
      // ==========================================================
      final updated = await TransactionService.instance.submitTodayReport(
        userCode: widget.userCode,
        storeCode: widget.storeCode,
      );

      if (!mounted) return;

      if (updated <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không còn sản phẩm chưa báo cáo'),
          ),
        );
        return;
      }

      // ==========================================================
      // 2. SUBMIT = SYNC
      //
      // Sau khi report_status được cập nhật, upload toàn bộ
      // transaction đang có sync_status = 0 lên Firebase.
      // ==========================================================
      final synced =
          await FirebaseSyncService.instance.syncAll();

      if (!mounted) return;

      // ==========================================================
      // 3. SUCCESS
      // ==========================================================
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã báo cáo & đồng bộ $synced giao dịch.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );

      // Submit + Sync thành công → quay về Home.
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      // Report có thể đã submit thành công nhưng Firebase sync
      // có thể thất bại. Không báo "Submit lỗi" chung chung.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã báo cáo, nhưng chưa đồng bộ được. Vui lòng kiểm tra kết nối.',
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ReportData>(
      future: reportFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F6F8),
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: const Color(0xFFF5F6F8),
            appBar: AppBar(
              backgroundColor: const Color(0xFF1565C0),
              title: const Text('Daily Report'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final report = snapshot.data ?? ReportData.empty();

        final lastSync =
            '${report.lastSync.hour.toString().padLeft(2, '0')}:'
            '${report.lastSync.minute.toString().padLeft(2, '0')}';

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6F8),

          // ========================================================
          // APP BAR
          // ========================================================

          appBar: AppBar(
            backgroundColor: const Color(0xFF1565C0),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              'Daily Report',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),

          // ========================================================
          // BODY
          // ========================================================

          body: RefreshIndicator(
            onRefresh: _handleRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ==================================================
                // 1. STORE CARD
                // ==================================================

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.store,
                              color: Color(0xFF1565C0),
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  report.storeName.isNotEmpty
                                      ? report.storeName
                                      : 'Cửa hàng: ${widget.storeCode}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Nhân viên: ${widget.userCode} | ${report.totalSku} SKU scanned',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ==================================================
                // 2. STICKY SUMMARY HEADER (Đã tối ưu chiều cao thu gọn)
                // ==================================================

                SliverPersistentHeader(
                  pinned: true,
                  delegate: _CollapsibleReportHeaderDelegate(
                    expandedHeight: 344.3,
                    collapsedHeight: 60.0, // Đã giảm từ 80.0 xuống 60.0 để loại bỏ khoảng trống thừa
                    totalSku: report.totalSku,
                    monthlyTarget: report.monthlyTarget,
                    targetAchievementPercent:
                        report.targetAchievementPercent,
                    openingInventoryValue: report.openingInventoryValue,
                    sales: report.todaySales.toStringAsFixed(0),
                    brandFocusSales: report.brandFocusSales,
                    lastSync: lastSync,
                  ),
                ),

                // ==================================================
                // 3. PRODUCT LIST HEADER
                // ==================================================

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Product List',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.shade300,
                            ),
                          ),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.sort,
                                size: 16,
                                color: Colors.grey,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Mới nhất',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 16,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ==================================================
                // 4. PRODUCT LIST
                // ==================================================

                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: ReportProductList(
                      products: report.products,
                    ),
                  ),
                ),

                // ==================================================
                // 5. PENDING REPORT WARNING
                // ==================================================

                SliverToBoxAdapter(
                  child: FutureBuilder<int>(
                    future: pendingReportFuture,
                    builder: (context, snapshot) {
                      final pending = snapshot.data ?? 0;

                      if (pending <= 0) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              '!',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 52,
                                fontWeight: FontWeight.w900,
                                height: 0.9,
                              ),
                            ),
                            const SizedBox(width: 10),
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
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // ==================================================
                // 6. SUBMIT REPORT BUTTON
                // ==================================================

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _submitReport,
                        icon: const Icon(
                          Icons.cloud_upload,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'SUBMIT REPORT',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // BOTTOM SPACE
                const SliverToBoxAdapter(
                  child: SizedBox(height: 24),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------
// COLLAPSIBLE REPORT HEADER DELEGATE
// ----------------------------------------------------------------------

class _CollapsibleReportHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  final double expandedHeight;
  final double collapsedHeight;

  final int totalSku;
  final double openingInventoryValue;
  final String sales;
  final double monthlyTarget;
  final double targetAchievementPercent;
  final double brandFocusSales;
  final String lastSync;

  _CollapsibleReportHeaderDelegate({
    required this.expandedHeight,
    required this.collapsedHeight,
    required this.totalSku,
    required this.openingInventoryValue,
    required this.sales,
    required this.monthlyTarget,
    required this.targetAchievementPercent,
    required this.brandFocusSales,
    required this.lastSync,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final progress = min(
      1.0,
      shrinkOffset / (expandedHeight - collapsedHeight),
    );

    final bool isCollapsed = progress > 0.3;

    return Container(
      color: const Color(0xFFF5F6F8),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 2, // Đã giảm padding dọc xuống mức tối thiểu để sát mép hơn
      ),
      child: Center(
        child: ReportSummaryCard(
          totalSku: totalSku,
          openingInventoryValue: openingInventoryValue,
          sales: sales,
          monthlyTarget: monthlyTarget,
          targetAchievementPercent: targetAchievementPercent,
          brandFocusSales: brandFocusSales,
          lastSync: lastSync,
          isCollapsed: isCollapsed,
        ),
      ),
    );
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => collapsedHeight;

  @override
  bool shouldRebuild(
    covariant _CollapsibleReportHeaderDelegate oldDelegate,
  ) {
    return oldDelegate.expandedHeight != expandedHeight ||
        oldDelegate.collapsedHeight != collapsedHeight ||
        oldDelegate.totalSku != totalSku ||
        oldDelegate.openingInventoryValue != openingInventoryValue ||
        oldDelegate.sales != sales ||
        oldDelegate.brandFocusSales != brandFocusSales ||
        oldDelegate.lastSync != lastSync;
  }
}