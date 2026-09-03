/// ------------------------------------------------------------
/// SellTrack
/// File: dashboard_screen.dart
/// Purpose: Collapsible Dashboard Screen for SellTrack V1
/// ------------------------------------------------------------

import 'dart:math';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'pg_detail_screen.dart';
import '../../widgets/admin_drawer.dart';
import '../../models/dashboard_model.dart';
import '../../models/store_health_model.dart';
import '../../services/dashboard_service.dart';

class DashboardScreen extends StatelessWidget {
  final String cdsCode;

  const DashboardScreen({
    super.key,
    required this.cdsCode,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DashboardModel>(
      stream: DashboardService.instance.watchTodayDashboard(
        cdsCode: cdsCode,
      ),
      builder: (context, snapshot) {
        final dashboard =
            snapshot.data ?? DashboardModel.empty();

        return Scaffold(
          drawer: const AdminDrawer(),
          backgroundColor: const Color(0xffF4F6FA),

          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
            centerTitle: true,

            title: const Text(
              "SellTrack",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),

            leading: Builder(
              builder: (context) {
                return IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                );
              },
            ),

            actions: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none,
                ),
                onPressed: () {},
              ),

              IconButton(
                icon: const Icon(
                  Icons.account_circle_outlined,
                ),
                onPressed: () {},
              ),
            ],
          ),

          body: CustomScrollView(
            slivers: [
              // ---------------------------------------------------
              // HEADER THÔNG TIN NGƯỜI DÙNG
              // ---------------------------------------------------

              const SliverToBoxAdapter(
                child: Padding(
                  padding:
                      EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Good Morning,",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),

                      SizedBox(height: 2),

                      Text(
                        "Quân Trần",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 2),

                      Text(
                        "CDS007",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ---------------------------------------------------
              // COLLAPSIBLE TODAY SUMMARY HEADER
              // ---------------------------------------------------

              SliverPersistentHeader(
                pinned: true,
                delegate:
                    _CollapsibleKpiHeaderDelegate(
                  expandedHeight: 239.0,
                  collapsedHeight: 75.0,

                  totalSales:
                      dashboard.salesOverall,

                  brandFocusSales:
                      dashboard.focusSales,

                  timeGone:
                      dashboard.timeProgress,

                  actualAchievement:
                      dashboard.achievement,

                  gap:
                      dashboard.gap,
                ),
              ),

              // ---------------------------------------------------
              // PG PERFORMANCE
              // ---------------------------------------------------

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "PG PERFORMANCE",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd/MM/yyyy').format(DateTime.now()),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (snapshot.connectionState == ConnectionState.waiting &&
                          dashboard.pgPerformance.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (snapshot.hasError)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text("Không tải được dữ liệu Dashboard"),
                          ),
                        )
                      else if (dashboard.pgPerformance.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text("Chưa có dữ liệu PG")),
                        )
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),

              if (dashboard.pgPerformance.isNotEmpty)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PgPerformanceHeaderDelegate(),
                ),

              if (dashboard.pgPerformance.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: _PgPerformanceTable(
                      data: dashboard.pgPerformance,
                      onTap: (pg) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PgDetailScreen(pg: pg),
                          ),
                        );
                      },
                    ),
                  ),
                ),

              // STORE HEALTH
              // ---------------------------------------------------

              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(
                    16,
                    10,
                    16,
                    4,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "STORE HEALTH",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        DateFormat('dd/MM/yyyy')
                            .format(DateTime.now()),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (snapshot.connectionState ==
                              ConnectionState.waiting &&
                          dashboard.storeHealth.isEmpty)
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(
                            vertical: 20,
                          ),
                          child: Center(
                            child:
                                CircularProgressIndicator(),
                          ),
                        )
                      else if (
                        dashboard.storeHealth.isEmpty
                      )
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          child: Text(
                            "Chưa có dữ liệu Store Health",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        )
                      else
                        ...dashboard.storeHealth.map(
                          (store) => Padding(
                            padding:
                                const EdgeInsets.only(
                              bottom: 10,
                            ),
                            child: StoreHealthCard(
                              store: store,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------
// DELEGATE NỘI SUY (INTERPOLATION) ANIMATION
// ----------------------------------------------------------------------

class _CollapsibleKpiHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  final double expandedHeight;
  final double collapsedHeight;
  final double totalSales;
  final double brandFocusSales;
  final double timeGone;
  final double actualAchievement;
  final double gap;

  _CollapsibleKpiHeaderDelegate({
    required this.expandedHeight,
    required this.collapsedHeight,
    required this.totalSales,
    required this.brandFocusSales,
    required this.timeGone,
    required this.actualAchievement,
    required this.gap,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final progress = min(
      1.0,
      shrinkOffset /
          (expandedHeight - collapsedHeight),
    );

    return Container(
      color: const Color(0xffF4F6FA),
      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 4,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // -------------------------------------------------------
          // Tiêu đề
          // -------------------------------------------------------

          AnimatedOpacity(
            duration:
                const Duration(milliseconds: 100),
            opacity: progress > 0.8
                ? 0.0
                : 1.0 - progress,
            child: progress > 0.6
                ? const SizedBox.shrink()
                : const Padding(
                    padding:
                        EdgeInsets.only(
                      bottom: 6.0,
                    ),
                    child: Text(
                      "TODAY'S SUMMARY",
                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                        letterSpacing: 1.1,
                        fontSize: 14,
                      ),
                    ),
                  ),
          ),

          // -------------------------------------------------------
          // Chuyển đổi Grid 2x2 / Thanh ngang
          // -------------------------------------------------------

          Expanded(
            child: progress < 0.5
                ? _buildExpandedGrid(
                    1.0 - (progress / 0.5),
                  )
                : _buildCollapsedBar(
                    (progress - 0.5) / 0.5,
                  ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Grid 2x2 khi mở rộng
  // ============================================================

  Widget _buildExpandedGrid(
    double opacity,
  ) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: GridView.count(
        crossAxisCount: 2,
        physics:
            const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.9,
        children: [
          _KpiCardExpanded(
            title: "Total Sales",
            value:
                "${NumberFormat("#,###").format(totalSales)} đ",
            icon: Icons.payments_rounded,
            color: Colors.green,
          ),

          _KpiCardExpanded(
            title: "Brand Focus",
            value:
                "${NumberFormat("#,###").format(brandFocusSales)} đ",
            icon: Icons.star_rounded,
            color: Colors.orange,
          ),

          _TimeGoneCard(
            timeGone: timeGone,
            actualAchievement: actualAchievement,
          ),

          _KpiCardExpanded(
            title: "Gap",
            value:
                "${NumberFormat("#,###").format(gap)} đ",
            icon:
                Icons.auto_graph_rounded,
            color: gap < 0
                ? Colors.red
                : Colors.green,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Thanh ngang 1x4 khi thu nhỏ
  // ============================================================

  Widget _buildCollapsedBar(
    double opacity,
  ) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withValues(
                alpha: 0.04,
              ),
              blurRadius: 6,
              offset:
                  const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceAround,
          children: [
            _KpiItemInline(
              label: "Total Sales",
              value:
                  "${(totalSales / 1000000).toStringAsFixed(1)}M",
              color: Colors.green,
            ),

            const _VerticalDivider(),

            _KpiItemInline(
              label: "Brand Focus",
              value:
                  "${(brandFocusSales / 1000000).toStringAsFixed(1)}M",
              color: Colors.orange,
            ),

            const _VerticalDivider(),

            _KpiItemInline(
              label: "Time Gone",
              value:
                  "${timeGone.toStringAsFixed(0)}%",
              color: Colors.blue,
            ),

            const _VerticalDivider(),

            _KpiItemInline(
              label: "Gap",
              value:
                  "${(gap / 1000000).toStringAsFixed(1)}M",
              color: gap < 0
                  ? Colors.red
                  : Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  @override
  double get maxExtent =>
      expandedHeight;

  @override
  double get minExtent =>
      collapsedHeight;

  @override
  bool shouldRebuild(
    covariant
        _CollapsibleKpiHeaderDelegate
            oldDelegate,
  ) =>
      true;
}

// ----------------------------------------------------------------------
// COMPONENTS WIDGETS
// ----------------------------------------------------------------------

class _TimeGoneCard extends StatelessWidget {
  final double timeGone;
  final double actualAchievement;

  const _TimeGoneCard({
    required this.timeGone,
    required this.actualAchievement,
  });

  @override
  Widget build(BuildContext context) {
    final double delta = actualAchievement - timeGone;
    final Color deltaColor = delta < 0
        ? Colors.red
        : delta > 0
            ? Colors.green
            : Colors.grey;

    final String deltaText =
        "${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(0)}%";

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Colors.blue.withValues(alpha: 0.12),
            child: const Icon(
              Icons.schedule_rounded,
              color: Colors.blue,
              size: 15,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Time Gone",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                Text(
                  "${timeGone.toStringAsFixed(0)}%",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  "Thực tế: ${actualAchievement.toStringAsFixed(0)}%  →  $deltaText",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: deltaColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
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

class _KpiCardExpanded
    extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCardExpanded({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 6,
            offset:
                const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor:
                color.withValues(
              alpha: 0.12,
            ),
            child: Icon(
              icon,
              color: color,
              size: 15,
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),

                Text(
                  value,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 13,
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

class _KpiItemInline
    extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiItemInline({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      mainAxisAlignment:
          MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
            fontSize: 13,
            color: color,
          ),
        ),

        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
            fontWeight:
                FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider
    extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      height: 20,
      width: 1,
      color: Colors.grey.shade300,
    );
  }
}

// ----------------------------------------------------------------------
// PG AVATAR
// ----------------------------------------------------------------------

class _PgAvatar
    extends StatelessWidget {
  final double radius;
  final String avatarUrl;
  final String avatarData;

  const _PgAvatar({
    required this.radius,
    required this.avatarUrl,
    required this.avatarData,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    ImageProvider? image;

    if (avatarData.trim().isNotEmpty) {
      try {
        image = MemoryImage(
          base64Decode(
            avatarData.trim(),
          ),
        );
      } catch (_) {
        image = null;
      }
    }

    if (image == null &&
        avatarUrl.trim().isNotEmpty) {
      image = NetworkImage(
        avatarUrl.trim(),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor:
          Colors.blue.shade100,
      backgroundImage: image,
      child: image == null
          ? Icon(
              Icons.person,
              color:
                  Colors.blue.shade700,
              size: radius,
            )
          : null,
    );
  }
}

// ----------------------------------------------------------------------
// STORE HEALTH CARD
// ----------------------------------------------------------------------

class StoreHealthCard
    extends StatefulWidget {
  final StoreHealthData store;

  const StoreHealthCard({
    super.key,
    required this.store,
  });

  @override
  State<StoreHealthCard>
      createState() =>
          _StoreHealthCardState();
}

class _StoreHealthCardState
    extends State<StoreHealthCard> {
  bool expanded = false;

  @override
  Widget build(
    BuildContext context,
  ) {
    final store = widget.store;

    final statusColor =
        _healthColor(
      store.healthStatus,
    );

    final statusIcon =
        _healthIcon(
      store.healthStatus,
    );

    return Material(
      color: Colors.transparent,

      child: InkWell(
        borderRadius:
            BorderRadius.circular(14),

        onTap: () {
          setState(() {
            expanded = !expanded;
          });
        },

        child: Container(
          padding:
              const EdgeInsets.all(12),

          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(14),

            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withValues(
                  alpha: 0.03,
                ),
                blurRadius: 6,
                offset:
                    const Offset(0, 2),
              ),
            ],
          ),

          child: Column(
            children: [
              // ==================================================
              // STORE HEADER
              // ==================================================

              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          store.storeName,
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(
                          height: 2,
                        ),

                        Text(
                          store.pgCode,
                          style:
                              const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 18),

                  Text(
                    "${store.stockDay.toStringAsFixed(0)} ngày",
                    style: TextStyle(
                      color: statusColor,
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(width: 6),

                  Icon(
                    statusIcon,
                    color: statusColor,
                    size: 19,
                  ),

                  const SizedBox(width: 2),

                  Icon(
                    expanded
                        ? Icons
                            .keyboard_arrow_up
                        : Icons
                            .keyboard_arrow_down,
                    color: Colors.grey,
                    size: 20,
                  ),
                ],
              ),

              // ==================================================
              // DETAIL
              // ==================================================

              if (expanded) ...[
                const SizedBox(
                  height: 12,
                ),

                const Divider(
                  height: 1,
                ),

                const SizedBox(
                  height: 8,
                ),

                _StoreHealthDetailRow(
                  label: "Tồn đầu",
                  value: _money(
                    store.openingValue,
                  ),
                ),

                _StoreHealthDetailRow(
                  label: "Nhập hàng",
                  value: _money(
                    store.receivedValue,
                  ),
                ),

                _StoreHealthDetailRow(
                  label: "Bán ra",
                  value: _money(
                    store.sellOutValue,
                  ),
                ),

                _StoreHealthDetailRow(
                  label: "Tồn thực tế",
                  value: _money(
                    store.actualClosingValue,
                  ),
                ),

                _StoreHealthDetailRow(
                  label: "Stock Day",
                  value:
                      "${store.stockDay.toStringAsFixed(0)} ngày",
                  valueColor:
                      statusColor,
                ),

                const SizedBox(
                  height: 4,
                ),

                Align(
                  alignment:
                      Alignment.centerRight,
                  child: Text(
                    store.healthStatus,
                    style: TextStyle(
                      color:
                          statusColor,
                      fontSize: 11,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _money(
    double value,
  ) {
    return NumberFormat(
      "#,###",
    ).format(value);
  }

  static Color _healthColor(
    String status,
  ) {
    switch (status) {
      case "TỒN RỦI RO":
        return Colors.red;

      case "HEALTHY":
        return Colors.green;

      case "TỒN THẤP":
      default:
        return Colors.orange;
    }
  }

  static IconData _healthIcon(
    String status,
  ) {
    switch (status) {
      case "TỒN RỦI RO":
        return Icons.warning_rounded;

      case "HEALTHY":
        return Icons.check_circle_rounded;

      case "TỒN THẤP":
      default:
        return Icons.arrow_downward_rounded;
    }
  }
}

// ----------------------------------------------------------------------
// STORE HEALTH DETAIL ROW
// ----------------------------------------------------------------------

class _StoreHealthDetailRow
    extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StoreHealthDetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 5,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(
            label,
            style:
                const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontWeight:
                  FontWeight.bold,
              fontSize: 12,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------
// PG PERFORMANCE TABLE
// ----------------------------------------------------------------------

class _PgPerformanceHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  static const double height = 46;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final tableWidth =
        max(1200.0, MediaQuery.sizeOf(context).width - 32.0);

    return Container(
      color: const Color(0xffF4F6FA),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(14),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: tableWidth,
            child: _PgPerformanceHeaderTable(),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(
    covariant _PgPerformanceHeaderDelegate oldDelegate,
  ) => false;
}

class _PgPerformanceHeaderTable extends StatelessWidget {
  const _PgPerformanceHeaderTable();

  static const Color sellTrackBlue = Color(0xff1976D2);

  static const Map<int, TableColumnWidth> widths = {
    0: FlexColumnWidth(2.1),
    1: FlexColumnWidth(1.45),
    2: FlexColumnWidth(1.45),
    3: FlexColumnWidth(1.35),
    4: FlexColumnWidth(1.35),
    5: FlexColumnWidth(1.65),
    6: FlexColumnWidth(1.55),
    7: FlexColumnWidth(1.25),
  };

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: const BoxDecoration(color: sellTrackBlue),
          children: const [
            _PgHeaderCell('PG'),
            _PgHeaderCell('MTD'),
            _PgHeaderCell('TARGET'),
            _PgHeaderCell('MTD %'),
            _PgHeaderCell('TODAY'),
            _PgHeaderCell('BRAND FOCUS'),
            _PgHeaderCell('BF TARGET'),
            _PgHeaderCell('BF %'),
          ],
        ),
      ],
    );
  }
}

class _PgHeaderCell extends StatelessWidget {
  final String text;

  const _PgHeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _PgPerformanceTable extends StatelessWidget {
  final List<PgPerformance> data;
  final ValueChanged<PgPerformance> onTap;

  const _PgPerformanceTable({
    required this.data,
    required this.onTap,
  });

  static const Map<int, TableColumnWidth> widths = {
    0: FlexColumnWidth(2.1),
    1: FlexColumnWidth(1.45),
    2: FlexColumnWidth(1.45),
    3: FlexColumnWidth(1.35),
    4: FlexColumnWidth(1.35),
    5: FlexColumnWidth(1.65),
    6: FlexColumnWidth(1.55),
    7: FlexColumnWidth(1.25),
  };

  static String _money(double value) {
    return '${NumberFormat("#,###").format(value)} đ';
  }

  @override
  Widget build(BuildContext context) {
    final tableWidth =
        max(1200.0, MediaQuery.sizeOf(context).width - 32.0);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: SizedBox(
          width: tableWidth,
          child: Column(
            children: data.map((pg) {
              return InkWell(
                onTap: () => onTap(pg),
                child: Table(
                  columnWidths: widths,
                  defaultVerticalAlignment:
                      TableCellVerticalAlignment.middle,
                  border: const TableBorder(
                    horizontalInside: BorderSide(
                      color: Color(0xffEEEEEE),
                      width: 0.8,
                    ),
                  ),
                  children: [
                    TableRow(
                      children: [
                        SizedBox(
                          height: 76,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              children: [
                                _PgAvatar(
                                  radius: 18,
                                  avatarUrl: pg.avatarUrl,
                                  avatarData: pg.avatarData,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pg.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        pg.pgCode,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _PgValueCell(_money(pg.mtdSales), bold: true),
                        _PgValueCell(_money(pg.target), grey: true),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: _PerformancePercent(value: pg.achievement),
                        ),
                        _PgValueCell(_money(pg.sales), bold: true),
                        _PgValueCell(_money(pg.brandFocusSales), bold: true),
                        _PgValueCell(_money(pg.brandFocusTarget), grey: true),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: _PerformancePercent(
                            value: pg.brandFocusAchievement,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _PgValueCell extends StatelessWidget {
  final String value;
  final bool bold;
  final bool grey;

  const _PgValueCell(
    this.value, {
    this.bold = false,
    this.grey = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
              color: grey ? Colors.grey : Colors.black87,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------
// PERFORMANCE PERCENT
// ----------------------------------------------------------------------

class _PerformancePercent extends StatelessWidget {
  final double value;

  const _PerformancePercent({
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final double progress =
        (value / 100).clamp(0.0, 1.0);

    final bool achieved = value >= 100;

    return SizedBox(
      width: 120,
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  Container(
                    height: 7,
                    color: Colors.red.shade100,
                  ),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      height: 7,
                      color: Colors.green.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            "${value.toStringAsFixed(1)}%",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: achieved
                  ? Colors.green.shade700
                  : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}