import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/menu.dart';

const portfolioMenus = [
  'About',
  'Education',
  'Skills',
  'Projects',
  'Experience',
  'Tambah Proyek',
  'Logout',
];

void main() {
  testWidgets('MyPortfolio shows the owner identity and all portfolio menus', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'MyPortfolio');
    expect(app.home, isA<MyHomePage>());
    expect(app.home, isA<StatelessWidget>());
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('MyPortfolio'), findsOneWidget);
    expect(find.text('2506656961'), findsOneWidget);
    expect(find.text('Michelle Yuyun Margarethy Aritonang'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);

    for (final menu in portfolioMenus) {
      expect(find.text(menu), findsOneWidget);
    }

    final homePage = app.home! as MyHomePage;
    final itemColors = homePage.items.map((item) => item.color).toSet();
    expect(itemColors.length, homePage.items.length);
  });

  testWidgets('each portfolio menu shows a matching SnackBar', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());

    for (final menu in portfolioMenus) {
      final menuFinder = find.text(menu);
      await tester.ensureVisible(menuFinder);
      await tester.tap(menuFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Kamu telah menekan tombol $menu!'), findsOneWidget);
    }
  });

  testWidgets('identity and menu layout fit common mobile widths', (
    WidgetTester tester,
  ) async {
    for (final width in [320.0, 375.0, 390.0, 440.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpWidget(const MyApp());

      expect(
        find.text('Michelle Yuyun Margarethy Aritonang'),
        findsOneWidget,
        reason: 'full owner name should remain available at $width px',
      );
      expect(find.text('Logout'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpWidget(const MyApp());
    expect(find.text('Michelle Yuyun Margarethy Aritonang'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
