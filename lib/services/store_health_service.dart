/// ------------------------------------------------------------
/// SellTrack V5
/// File: store_health_service.dart
/// Module: CDS Dashboard
/// Purpose: Store Health Business Logic
///
/// IMPORTANT:
/// - Dashboard Web đọc Inventory từ Firestore
/// - Product Price cũng đọc từ Firestore
/// - KHÔNG phụ thuộc SQLite ProductService
/// ------------------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/store_health_model.dart';

class StoreHealthService {
  StoreHealthService._();

  static final StoreHealthService instance =
      StoreHealthService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // ============================================================
  // LOAD STORE HEALTH FOR CDS
  // ============================================================

  Future<List<StoreHealthData>> loadForCds({
    required String cdsCode,
    required DateTime now,
  }) async {
    try {
      // ----------------------------------------------------------
      // 1. LOAD ACTIVE PG
      // ----------------------------------------------------------

      final users = await _firestore
          .collection('users')
          .where(
            'role',
            isEqualTo: 'PG',
          )
          .where(
            'active',
            isEqualTo: true,
          )
          .get();

      final stores = <String, _StoreSeed>{};

      for (final doc in users.docs) {
        final data = doc.data();

        final pgCode =
            (data['user_code'] ?? '')
                .toString()
                .trim();

        final pgCds =
            (data['cds_code'] ??
                    data['cds'] ??
                    '')
                .toString()
                .trim();

        final storeCode =
            (data['store_code'] ?? '')
                .toString()
                .trim();

        if (pgCode.isEmpty ||
            storeCode.isEmpty ||
            pgCds != cdsCode) {
          continue;
        }

        stores.putIfAbsent(
          storeCode,
          () => _StoreSeed(
            storeCode: storeCode,
            storeName:
                (data['store_name'] ?? '')
                    .toString()
                    .trim(),
            pgCode: pgCode,
          ),
        );
      }

      debugPrint(
        'STORE HEALTH: CDS=$cdsCode '
        'stores=${stores.length}',
      );

      // ----------------------------------------------------------
      // 2. LOAD FIRESTORE PRODUCT MASTER
      //
      // IMPORTANT:
      // Firestore field = unit_price
      //
      // ProductService SQLite is NOT used here.
      // ----------------------------------------------------------

      final productSnapshot = await _firestore
          .collection('products')
          .get();

      final priceByBarcode =
          <String, double>{};

      for (final doc in productSnapshot.docs) {
        final data = doc.data();

        final barcode =
            (data['barcode'] ??
                    doc.id)
                .toString()
                .trim();

        if (barcode.isEmpty) {
          continue;
        }

        final price =
            _num(
          data['unit_price'],
        );

        priceByBarcode[barcode] = price;
      }

      debugPrint(
        'STORE HEALTH: '
        'Firestore Products=${priceByBarcode.length}',
      );

      // ----------------------------------------------------------
      // 3. BUILD RESULT
      // ----------------------------------------------------------

      final result =
          <StoreHealthData>[];

      for (final seed in stores.values) {
        final inventory =
            await _loadInventory(
          storeCode: seed.storeCode,
          pgCode: seed.pgCode,
          now: now,
          priceByBarcode:
              priceByBarcode,
        );

        final sellOut =
            await _loadMtdSellOut(
          storeCode: seed.storeCode,
          now: now,
        );

        final opening =
            inventory.openingValue;

        final received =
            inventory.receivedValue;

        final actualClosing =
            inventory.actualClosingValue;

        // --------------------------------------------------------
        // STOCK DAY
        // --------------------------------------------------------

        final dailySellOut =
            sellOut / 26.0;

        final stockDay =
            dailySellOut > 0
                ? actualClosing /
                    dailySellOut
                : 0.0;

        // --------------------------------------------------------
        // HEALTH STATUS
        // --------------------------------------------------------

        final status =
            stockDay > 60
                ? 'TỒN RỦI RO'
                : stockDay >= 50
                    ? 'HEALTHY'
                    : 'TỒN THẤP';

        result.add(
          StoreHealthData(
            storeCode:
                seed.storeCode,
            storeName:
                seed.storeName.isEmpty
                    ? seed.storeCode
                    : seed.storeName,
            pgCode:
                seed.pgCode,
            openingValue:
                opening,
            receivedValue:
                received,
            sellOutValue:
                sellOut,
            actualClosingValue:
                actualClosing,
            stockDay:
                stockDay,
            healthStatus:
                status,
          ),
        );
      }

      // ----------------------------------------------------------
      // SORT STORE NAME
      // ----------------------------------------------------------

      result.sort(
        (a, b) =>
            a.storeName.compareTo(
          b.storeName,
        ),
      );

      return result;
    } catch (e, stack) {
      debugPrint(
        'STORE HEALTH ERROR: $e',
      );

      debugPrintStack(
        stackTrace: stack,
      );

      return <StoreHealthData>[];
    }
  }

  // ============================================================
  // LOAD INVENTORY
  // ============================================================

  Future<_InventoryMoney> _loadInventory({
    required String storeCode,
    required String pgCode,
    required DateTime now,
    required Map<String, double>
        priceByBarcode,
  }) async {
    // ----------------------------------------------------------
    // LOAD INVENTORY PERIOD
    //
    // Inventory của SellTrack chạy theo CHU KỲ INVENTORY,
    // không phụ thuộc ngày 01 của tháng Calendar.
    //
    // Ưu tiên:
    // 1. Period đang hiệu lực tại thời điểm hiện tại:
    //      period_start <= now <= period_end
    // 2. Nếu period_end không có / không khớp:
    //      lấy period mới nhất có period_start <= now.
    //
    // Không được lọc kiểu:
    //      period_start >= ngày 01 của tháng hiện tại
    // vì inventory có thể bắt đầu từ giữa tháng trước nhưng
    // vẫn là inventory period đang dùng cho 30 ngày hiện tại.
    // ----------------------------------------------------------

    final periods = await _firestore
        .collection('inventory_period')
        .where(
          'store_code',
          isEqualTo: storeCode,
        )
        .where(
          'user_code',
          isEqualTo: pgCode,
        )
        .get();

    if (periods.docs.isEmpty) {
      debugPrint(
        'STORE HEALTH: '
        'No inventory period '
        'store=$storeCode '
        'pg=$pgCode',
      );

      return const _InventoryMoney.zero();
    }

    final candidates = periods.docs.where((doc) {
      final data = doc.data();

      final periodStart =
          _parseDate(data['period_start']);

      if (periodStart == null ||
          periodStart.isAfter(now)) {
        return false;
      }

      return true;
    }).toList();

    if (candidates.isEmpty) {
      debugPrint(
        'STORE HEALTH: '
        'No valid inventory period before now '
        'store=$storeCode '
        'pg=$pgCode',
      );

      return const _InventoryMoney.zero();
    }

    // ----------------------------------------------------------
    // CHOOSE PERIOD
    //
    // Nếu có period_end thì ưu tiên period đang active.
    // Nếu không có active period, lấy period_start mới nhất
    // nhưng không được nằm trong tương lai.
    // ----------------------------------------------------------

    QueryDocumentSnapshot<Map<String, dynamic>>? activePeriod;

    for (final doc in candidates) {
      final data = doc.data();

      final periodStart =
          _parseDate(data['period_start']);

      final periodEnd =
          _parseDate(data['period_end']);

      if (periodStart == null) {
        continue;
      }

      final isActive =
          !periodStart.isAfter(now) &&
          (periodEnd == null ||
              !now.isAfter(periodEnd));

      if (isActive) {
        if (activePeriod == null) {
          activePeriod = doc;
        } else {
          final currentStart =
              _parseDate(
                    activePeriod!.data()['period_start'],
                  ) ??
                  DateTime(1900);

          if (periodStart.isAfter(currentStart)) {
            activePeriod = doc;
          }
        }
      }
    }

    final period =
        activePeriod ??
        (candidates..sort((a, b) {
          final da =
              _parseDate(
                    a.data()['period_start'],
                  ) ??
                  DateTime(1900);

          final db =
              _parseDate(
                    b.data()['period_start'],
                  ) ??
                  DateTime(1900);

          return db.compareTo(da);
        })).first;

    final periodId =
        (period.data()['period_id'] ??
                period.id)
            .toString()
            .trim();

    debugPrint(
      '========================================',
    );

    debugPrint(
      'STORE HEALTH INVENTORY',
    );

    debugPrint(
      'Inventory period selected for 30-day cycle',
    );

    debugPrint(
      'Store     : $storeCode',
    );

    debugPrint(
      'PG        : $pgCode',
    );

    debugPrint(
      'Period ID : $periodId',
    );

    debugPrint(
      '========================================',
    );

    // ----------------------------------------------------------
    // LOAD INVENTORY DETAIL
    // ----------------------------------------------------------

    final details = await _firestore
        .collection(
          'inventory_period_detail',
        )
        .where(
          'period_id',
          isEqualTo: periodId,
        )
        .get();

    double opening = 0;
    double received = 0;
    double closing = 0;

    int validPriceRows = 0;
    int missingPriceRows = 0;

    // ----------------------------------------------------------
    // CALCULATE INVENTORY VALUE
    // ----------------------------------------------------------

    for (final doc
        in details.docs) {
      final data =
          doc.data();

      final barcode =
          (data['barcode'] ?? '')
              .toString()
              .trim();

      if (barcode.isEmpty) {
        continue;
      }

      final price =
          priceByBarcode[barcode];

      if (price == null ||
          price <= 0) {
        missingPriceRows++;

        debugPrint(
          'STORE HEALTH: '
          'PRICE NOT FOUND '
          'barcode=$barcode',
        );

        continue;
      }

      validPriceRows++;

      final openingQty =
          _num(
        data['opening_qty'],
      );

      final receivedQty =
          _num(
        data['received_qty'],
      );

      final closingQty =
          _num(
        data['closing_qty'],
      );

      // --------------------------------------------------------
      // TỒN ĐẦU
      // --------------------------------------------------------

      opening +=
          openingQty * price;

      // --------------------------------------------------------
      // NHẬP HÀNG
      // --------------------------------------------------------

      received +=
          receivedQty * price;

      // --------------------------------------------------------
      // TỒN THỰC TẾ
      //
      // Chỉ lấy closing_qty đã scan thực tế.
      // Không tính theoretical closing.
      // --------------------------------------------------------

      if (data['closing_qty'] != null) {
        closing +=
            closingQty * price;
      }

      debugPrint(
        'INVENTORY SKU | '
        'barcode=$barcode | '
        'price=$price | '
        'opening=$openingQty | '
        'received=$receivedQty | '
        'closing=$closingQty',
      );
    }

    // ----------------------------------------------------------
    // DEBUG RESULT
    // ----------------------------------------------------------

    debugPrint(
      '----------------------------------------',
    );

    debugPrint(
      'Inventory Details : '
      '${details.docs.length}',
    );

    debugPrint(
      'Valid Price Rows  : '
      '$validPriceRows',
    );

    debugPrint(
      'Missing Price     : '
      '$missingPriceRows',
    );

    debugPrint(
      'Opening Value     : '
      '$opening',
    );

    debugPrint(
      'Received Value    : '
      '$received',
    );

    debugPrint(
      'Actual Closing    : '
      '$closing',
    );

    debugPrint(
      '----------------------------------------',
    );

    return _InventoryMoney(
      openingValue:
          opening,
      receivedValue:
          received,
      actualClosingValue:
          closing,
    );
  }

  // ============================================================
  // LOAD MTD SELL OUT
  // ============================================================

  Future<double> _loadMtdSellOut({
    required String storeCode,
    required DateTime now,
  }) async {
    final start = DateTime(
      now.year,
      now.month,
      1,
    );

    final end =
        now.add(
      const Duration(
        days: 1,
      ),
    );

    final snapshot =
        await _firestore
            .collection(
              'transactions',
            )
            .where(
              'store_code',
              isEqualTo: storeCode,
            )
            .get();

    double total = 0;

    for (final doc
        in snapshot.docs) {
      final data =
          doc.data();

      final date =
          _parseDate(
        data['txn_datetime'],
      );

      if (date == null ||
          date.isBefore(start) ||
          !date.isBefore(end)) {
        continue;
      }

      total +=
          _num(
        data['amount'],
      );
    }

    return total;
  }

  // ============================================================
  // NUMBER
  // ============================================================

  static double _num(
    dynamic value,
  ) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value?.toString() ?? '',
        ) ??
        0;
  }

  // ============================================================
  // DATE
  // ============================================================

  static DateTime? _parseDate(
    dynamic value,
  ) {
    if (value is Timestamp) {
      return value.toDate();
    }

    return DateTime.tryParse(
      value?.toString() ?? '',
    );
  }
}

// ============================================================
// STORE SEED
// ============================================================

class _StoreSeed {
  final String storeCode;
  final String storeName;
  final String pgCode;

  const _StoreSeed({
    required this.storeCode,
    required this.storeName,
    required this.pgCode,
  });
}

// ============================================================
// INVENTORY MONEY
// ============================================================

class _InventoryMoney {
  final double openingValue;
  final double receivedValue;
  final double actualClosingValue;

  const _InventoryMoney({
    required this.openingValue,
    required this.receivedValue,
    required this.actualClosingValue,
  });

  const _InventoryMoney.zero()
      : openingValue = 0,
        receivedValue = 0,
        actualClosingValue = 0;
}