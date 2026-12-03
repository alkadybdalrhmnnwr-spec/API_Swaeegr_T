import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('App initializes GetMaterialApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: SizedBox(),
      ),
    );
    expect(find.byType(GetMaterialApp), findsOneWidget);
  });
}