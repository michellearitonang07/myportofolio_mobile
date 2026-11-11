// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myportofolio_mobile/main.dart';

void main() {
  testWidgets('MyPortfolio shows the owner identity and portfolio menus', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'MyPortfolio');
    expect(find.text('MyPortfolio'), findsOneWidget);
    expect(find.text('2506656961'), findsOneWidget);
    expect(find.text('Michelle Yuyun Margarethy Aritonang'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);

    for (final menu in [
      'About',
      'Education',
      'Skills',
      'Projects',
      'Experience',
    ]) {
      expect(find.text(menu), findsOneWidget);
    }
  });

  testWidgets('tapping a portfolio menu shows its SnackBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('About'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Kamu telah menekan tombol About!'), findsOneWidget);
  });
}
