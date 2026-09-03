import 'package:flutter_test/flutter_test.dart';

import 'package:selltrack/inventory/goods_received_import_service.dart';

void main() {
  final importService =
      GoodsReceivedImportService.instance;

  group('Goods Received Import Engine', () {
    // ==========================================================
    // TEST 1
    // Nhập 1 -> Nhập 4
    // ==========================================================

    test(
      'Calculate GR from Nhập 1 -> Nhập 4',
      () async {
        final rows = [
          {
            'Barcode': '61041765',
            'SKU Name': 'Test Product A',
            'Price': 10000,
            'Nhập 1': 6,
            'Nhập 2': 6,
            'Nhập 3': 1,
            'Nhập 4': 2,
          },
          {
            'Barcode': '61054902',
            'SKU Name': 'Test Product B',
            'Price': 20000,
            'Nhập 1': 3,
            'Nhập 2': 0,
            'Nhập 3': 2,
            'Nhập 4': 0,
          },
        ];

        final result =
            await importService.validateRows(
          rows: rows,
        );

        expect(result.length, 2);

        expect(
          result[0]['barcode'],
          '61041765',
        );

        expect(
          result[0]['received_qty'],
          15,
        );

        expect(
          result[1]['barcode'],
          '61054902',
        );

        expect(
          result[1]['received_qty'],
          5,
        );
      },
    );

    // ==========================================================
    // TEST 2
    // Direct Qty
    // ==========================================================

    test(
      'Accept normalized received_qty',
      () async {
        final rows = [
          {
            'barcode': '61041765',
            'product_name': 'Test Product',
            'received_qty': 10,
            'unit_price': 15000,
          },
        ];

        final result =
            await importService.validateRows(
          rows: rows,
        );

        expect(result.length, 1);

        expect(
          result.first['received_qty'],
          10,
        );
      },
    );

    // ==========================================================
    // TEST 3
    // Multiple GR entries
    // ==========================================================

    test(
      'Multiple GR entries calculate independently',
      () async {
        final batch1 = [
          {
            'Barcode': '61041765',
            'Nhập 1': 6,
            'Nhập 2': 6,
            'Nhập 3': 1,
            'Nhập 4': 2,
          },
        ];

        final batch2 = [
          {
            'Barcode': '61041765',
            'Nhập 1': 4,
            'Nhập 2': 0,
            'Nhập 3': 0,
            'Nhập 4': 0,
          },
        ];

        final result1 =
            await importService.validateRows(
          rows: batch1,
        );

        final result2 =
            await importService.validateRows(
          rows: batch2,
        );

        expect(
          result1.first['received_qty'],
          15,
        );

        expect(
          result2.first['received_qty'],
          4,
        );

        // Total expected across two batches:
        //
        // 15 + 4 = 19

        final total =
            (result1.first['received_qty'] as int) +
            (result2.first['received_qty'] as int);

        expect(total, 19);
      },
    );

    // ==========================================================
    // TEST 4
    // Negative Qty must fail
    // ==========================================================

    test(
      'Negative GR quantity must be rejected',
      () async {
        final rows = [
          {
            'Barcode': '61041765',
            'Nhập 1': -1,
            'Nhập 2': 0,
            'Nhập 3': 0,
            'Nhập 4': 0,
          },
        ];

        expect(
          () => importService.validateRows(
            rows: rows,
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );

    // ==========================================================
    // TEST 5
    // Barcode required
    // ==========================================================

    test(
      'Barcode is required',
      () async {
        final rows = [
          {
            'SKU Name': 'Test Product',
            'Nhập 1': 5,
          },
        ];

        expect(
          () => importService.validateRows(
            rows: rows,
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );

    // ==========================================================
    // TEST 6
    // Zero GR must be rejected
    // ==========================================================

    test(
      'Zero GR must be rejected',
      () async {
        final rows = [
          {
            'Barcode': '61041765',
            'Nhập 1': 0,
            'Nhập 2': 0,
            'Nhập 3': 0,
            'Nhập 4': 0,
          },
        ];

        expect(
          () => importService.validateRows(
            rows: rows,
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );
  });
}