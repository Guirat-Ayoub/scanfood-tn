import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scanfood_tn/screens/home_screen.dart';

void main() {
  testWidgets('ScanFood TN home screen renders', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('ScanFood'), findsOneWidget);
    expect(find.text('Scan a product'), findsOneWidget);
    expect(find.text('Food Expenses'), findsOneWidget);
    expect(find.text('Food Budget'), findsOneWidget);
  });
}
