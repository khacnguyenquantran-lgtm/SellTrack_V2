/// ------------------------------------------------------------
/// SellTrack V5
/// File: goods_received_repository_test.dart
/// Module: Inventory
/// Purpose: SQLite integration test for Goods Received
///
/// Database Schema Version : V7
/// ------------------------------------------------------------

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../lib/database/database_helper.dart';
import '../../lib/database/tables.dart';
import '../../lib/inventory/goods_received_repository.dart';

void main() {
     sqfliteFfiInit();
     databaseFactory = databaseFactoryFfi;
  final repository = GoodsReceivedRepository.instance;

  late String testPeriodId;
  late String batch1;
  late String batch2;

  setUp(() async {
    final db = await DatabaseHelper.instance.database;

    final timestamp =
        DateTime.now().microsecondsSinceEpoch;

    testPeriodId =
        'TEST_GR_PERIOD_$timestamp';

    batch1 =
        'TEST_GR_BATCH_001_$timestamp';

    batch2 =
        'TEST_GR_BATCH_002_$timestamp';

    await db.insert(
      DBTables.inventoryPeriod,
      {
        'period_id': testPeriodId,
        'store_code': 'TEST_STORE',
        'user_code': 'TEST_USER',
        'period_name': 'TEST GR PERIOD',
        'period_start':
            DateTime.now().toIso8601String(),
        'period_end': null,
        'status': 'OPEN',
        'created_at':
            DateTime.now().toIso8601String(),
        'closed_at': null,
        'synced': 0,
      },
    );
  });

  tearDown(() async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      DBTables.inventoryGoodsReceived,
      where: 'period_id = ?',
      whereArgs: [testPeriodId],
    );

    await db.delete(
      DBTables.inventoryPeriodDetail,
      where: 'period_id = ?',
      whereArgs: [testPeriodId],
    );

    await db.delete(
      DBTables.inventoryPeriod,
      where: 'period_id = ?',
      whereArgs: [testPeriodId],
    );
  });

  group(
    'Goods Received Repository SQLite',
    () {
      // ========================================================
      // TEST 1
      // Insert first GR batch
      // ========================================================

      test(
        'Insert GR Batch 001',
        () async {
          final inserted =
              await repository.insertGoodsReceivedBatch(
            periodId: testPeriodId,
            importBatchId: batch1,
            items: [
              {
                'barcode': '61041765',
                'sku_code': 'SKU_TEST_01',
                'product_name': 'Test Product A',
                'received_qty': 15,
                'unit_price': 10000,
                'total_value': 150000,
              },
              {
                'barcode': '61054902',
                'sku_code': 'SKU_TEST_02',
                'product_name': 'Test Product B',
                'received_qty': 5,
                'unit_price': 20000,
                'total_value': 100000,
              },
            ],
          );

          expect(inserted, 2);

          final rows =
              await repository.getGoodsReceivedByPeriod(
            periodId: testPeriodId,
          );

          expect(rows.length, 2);

          final total =
              await repository.getTotalGoodsReceived(
            periodId: testPeriodId,
          );

          expect(total, 20);
        },
      );

      // ========================================================
      // TEST 2
      // Check GR by barcode
      // ========================================================

      test(
        'Get GR by Barcode',
        () async {
          await repository.insertGoodsReceivedBatch(
            periodId: testPeriodId,
            importBatchId: batch1,
            items: [
              {
                'barcode': '61041765',
                'received_qty': 15,
                'unit_price': 10000,
                'total_value': 150000,
              },
              {
                'barcode': '61054902',
                'received_qty': 5,
                'unit_price': 20000,
                'total_value': 100000,
              },
            ],
          );

          final rows =
              await repository.getGoodsReceivedByBarcode(
            periodId: testPeriodId,
            barcode: '61041765',
          );

          expect(rows.length, 1);
          expect(
            rows.first['received_qty'],
            15,
          );
        },
      );

      // ========================================================
      // TEST 3
      // Multiple batches accumulate correctly
      // ========================================================

      test(
        'Multiple GR batches accumulate correctly',
        () async {
          await repository.insertGoodsReceivedBatch(
            periodId: testPeriodId,
            importBatchId: batch1,
            items: [
              {
                'barcode': '61041765',
                'received_qty': 15,
                'unit_price': 10000,
                'total_value': 150000,
              },
              {
                'barcode': '61054902',
                'received_qty': 5,
                'unit_price': 20000,
                'total_value': 100000,
              },
            ],
          );

          await repository.insertGoodsReceivedBatch(
            periodId: testPeriodId,
            importBatchId: batch2,
            items: [
              {
                'barcode': '61041765',
                'received_qty': 4,
                'unit_price': 10000,
                'total_value': 40000,
              },
            ],
          );

          final totalSku1 =
              await repository
                  .getTotalGoodsReceivedByBarcode(
            periodId: testPeriodId,
            barcode: '61041765',
          );

          final totalSku2 =
              await repository
                  .getTotalGoodsReceivedByBarcode(
            periodId: testPeriodId,
            barcode: '61054902',
          );

          expect(totalSku1, 19);
          expect(totalSku2, 5);

          final total =
              await repository.getTotalGoodsReceived(
            periodId: testPeriodId,
          );

          expect(total, 24);
        },
      );

      // ========================================================
      // TEST 4
      // Duplicate batch must be rejected
      // ========================================================

      test(
        'Duplicate import batch must be rejected',
        () async {
          await repository.insertGoodsReceivedBatch(
            periodId: testPeriodId,
            importBatchId: batch1,
            items: [
              {
                'barcode': '61041765',
                'received_qty': 15,
              },
            ],
          );

          expect(
            () => repository.insertGoodsReceivedBatch(
              periodId: testPeriodId,
              importBatchId: batch1,
              items: [
                {
                  'barcode': '61041765',
                  'received_qty': 10,
                },
              ],
            ),
            throwsA(isA<StateError>()),
          );
        },
      );

      // ========================================================
      // TEST 5
      // Get import batches
      // ========================================================

      test(
        'Get import batches',
        () async {
          await repository.insertGoodsReceivedBatch(
            periodId: testPeriodId,
            importBatchId: batch1,
            items: [
              {
                'barcode': '61041765',
                'received_qty': 15,
              },
              {
                'barcode': '61054902',
                'received_qty': 5,
              },
            ],
          );

          await repository.insertGoodsReceivedBatch(
            periodId: testPeriodId,
            importBatchId: batch2,
            items: [
              {
                'barcode': '61041765',
                'received_qty': 4,
              },
            ],
          );

          final batches =
              await repository.getImportBatches(
            periodId: testPeriodId,
          );

          expect(batches.length, 2);

          expect(
            batches.first['row_count'],
            2,
          );

          expect(
            batches.first['total_qty'],
            20,
          );

          expect(
            batches.last['row_count'],
            1,
          );

          expect(
            batches.last['total_qty'],
            4,
          );
        },
      );

      // ========================================================
      // TEST 6
      // Transaction rollback
      // ========================================================

      test(
        'Batch failure must rollback entire transaction',
        () async {
          expect(
            () => repository.insertGoodsReceivedBatch(
              periodId: testPeriodId,
              importBatchId: batch1,
              items: [
                {
                  'barcode': '61041765',
                  'received_qty': 15,
                },
                {
                  'barcode': '',
                  'received_qty': 5,
                },
              ],
            ),
            throwsA(isA<ArgumentError>()),
          );

          final rows =
              await repository.getGoodsReceivedByPeriod(
            periodId: testPeriodId,
          );

          expect(rows, isEmpty);
        },
      );
    },
  );
}