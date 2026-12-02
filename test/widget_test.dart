import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servisin/main.dart';

void main() {
  testWidgets('Smoke test ServisIn portal', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: RolePortalSelectorPage()));
    expect(find.text('ServisIn'), findsOneWidget);
  });
}