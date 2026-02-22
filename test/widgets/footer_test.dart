import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_couture/widgets/footer.dart';

void main() {
  testWidgets('Footer displays copyright text', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Footer())));
    expect(find.text('© ASIELLE WASSA – Tous droits réservés'), findsOneWidget);
  });
}
