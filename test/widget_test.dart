import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MT SellTrack smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('MT SellTrack'),
          ),
        ),
      ),
    );

    expect(find.text('MT SellTrack'), findsOneWidget);
  });
}