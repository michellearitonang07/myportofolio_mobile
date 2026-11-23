import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';

const portfolioMenus = [
  'About',
  'Education',
  'Skills',
  'Projects',
  'Experience',
  'Tambah Proyek',
  'Tambah Edukasi',
  'Logout',
];

void main() {
  testWidgets('home retains the portfolio identity and all existing menus', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'MyPortfolio');
    expect(app.home, isA<MyHomePage>());
    expect(app.home, isA<StatelessWidget>());
    expect(find.text('2506656961'), findsOneWidget);
    expect(find.text('Michelle Yuyun Margarethy Aritonang'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);

    for (final menu in portfolioMenus) {
      expect(find.text(menu), findsOneWidget);
    }

    final homePage = app.home! as MyHomePage;
    expect(
      homePage.items.map((item) => item.color).toSet().length,
      homePage.items.length,
    );
  });

  testWidgets('non-navigation portfolio cards keep their matching SnackBars', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());

    for (final menu in portfolioMenus.where(
      (name) => name != 'Tambah Proyek' && name != 'Tambah Edukasi',
    )) {
      final menuFinder = find.text(menu);
      await tester.ensureVisible(menuFinder);
      await tester.tap(menuFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Kamu telah menekan tombol $menu!'), findsOneWidget);
    }
  });

  testWidgets('drawer navigates between Home and Add Project', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('My Portfolio'), findsOneWidget);
    expect(
      find.text('Explore personal projects and experiences!'),
      findsOneWidget,
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Add Project'), findsOneWidget);
    expect(find.text('Add Education'), findsOneWidget);

    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectFormPage), findsOneWidget);
    expect(find.text('Add Project Form'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
    expect(find.text('MyPortfolio'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Education'));
    await tester.pumpAndSettle();
    expect(find.byType(EducationFormPage), findsOneWidget);
    expect(find.text('Tambah Edukasi'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('Add Project card pushes the form and Back returns Home', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());

    final addProject = find.text('Tambah Proyek');
    await tester.ensureVisible(addProject);
    await tester.tap(addProject);
    await tester.pumpAndSettle();

    expect(find.byType(ProjectFormPage), findsOneWidget);
    expect(find.text('Add Project Form'), findsOneWidget);
    expect(
      find.text('Kamu telah menekan tombol Tambah Proyek!'),
      findsOneWidget,
    );

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    expect(navigator.canPop(), isTrue);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('Tambah Edukasi card pushes its form and Back returns Home', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());

    final addEducation = find.text('Tambah Edukasi');
    await tester.ensureVisible(addEducation);
    await tester.tap(addEducation);
    await tester.pumpAndSettle();

    expect(find.byType(EducationFormPage), findsOneWidget);
    expect(
      find.text('Kamu telah menekan tombol Tambah Edukasi!'),
      findsOneWidget,
    );
    expect(find.text('Institusi Pendidikan'), findsOneWidget);
    expect(find.text('Program Studi / Fakultas'), findsOneWidget);
    expect(find.text('Jenjang / Gelar'), findsOneWidget);
    expect(find.text('Periode Pendidikan'), findsOneWidget);

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    expect(navigator.canPop(), isTrue);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
  });

  testWidgets('project form rejects empty and whitespace required fields', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: ProjectFormPage()));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Nama proyek tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Deskripsi proyek tidak boleh kosong!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(0), '   ');
    await tester.enterText(find.byType(TextFormField).at(1), ' \n ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Nama proyek tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Deskripsi proyek tidak boleh kosong!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('valid project shows all data and OK resets the form', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: ProjectFormPage()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Portfolio App');
    await tester.enterText(fields.at(1), 'A personal project portfolio.');
    await tester.enterText(fields.at(2), 'Flutter, Django');
    await tester.enterText(fields.at(3), 'https://example.com/project');

    final category = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    expect(find.text('Web Development'), findsWidgets);
    expect(find.text('Mobile Development'), findsOneWidget);
    expect(find.text('Machine Learning'), findsOneWidget);
    expect(find.text('Data Science'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    await tester.tap(find.text('Data Science').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Proyek berhasil ditambahkan!'), findsOneWidget);
    expect(find.text('Nama Proyek: Portfolio App'), findsOneWidget);
    expect(
      find.text('Deskripsi: A personal project portfolio.'),
      findsOneWidget,
    );
    expect(find.text('Kategori: Data Science'), findsOneWidget);
    expect(find.text('Teknologi: Flutter, Django'), findsOneWidget);
    expect(find.text('Tautan: https://example.com/project'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(
      tester
          .state<FormFieldState<String>>(
            find.byType(DropdownButtonFormField<String>),
          )
          .value,
      'Web Development',
    );
    final editableFields = tester.widgetList<EditableText>(
      find.byType(EditableText),
    );
    expect(editableFields, hasLength(4));
    for (final field in editableFields) {
      expect(field.controller.text, isEmpty);
    }
  });

  testWidgets('education form rejects empty and whitespace required fields', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: EducationFormPage()));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Institusi pendidikan tidak boleh kosong!'),
      findsOneWidget,
    );
    expect(
      find.text('Program studi / fakultas tidak boleh kosong!'),
      findsOneWidget,
    );
    expect(find.text('Jenjang / gelar tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Periode pendidikan tidak boleh kosong!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '   ');
    await tester.enterText(fields.at(1), '\t ');
    await tester.enterText(fields.at(2), ' \n ');
    await tester.enterText(fields.at(3), '  ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Institusi pendidikan tidak boleh kosong!'),
      findsOneWidget,
    );
    expect(
      find.text('Program studi / fakultas tidak boleh kosong!'),
      findsOneWidget,
    );
    expect(find.text('Jenjang / gelar tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Periode pendidikan tidak boleh kosong!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('valid education shows all entered data in a dialog', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: EducationFormPage()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Universitas Indonesia');
    await tester.enterText(
      fields.at(1),
      'Sistem Informasi, Fakultas Ilmu Komputer',
    );
    await tester.enterText(fields.at(2), 'Sarjana Sistem Informasi');
    await tester.enterText(fields.at(3), '2025 — Sekarang');

    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Edukasi berhasil ditambahkan!'), findsOneWidget);
    expect(
      find.text('Institusi Pendidikan: Universitas Indonesia'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Program Studi / Fakultas: Sistem Informasi, Fakultas Ilmu Komputer',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Jenjang / Gelar: Sarjana Sistem Informasi'),
      findsOneWidget,
    );
    expect(find.text('Periode Pendidikan: 2025 — Sekarang'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
  });

  testWidgets('project and education forms scroll at narrow mobile sizes', (
    WidgetTester tester,
  ) async {
    for (final size in [const Size(320, 568), const Size(375, 667)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(const MaterialApp(home: EducationFormPage()));

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      await tester.ensureVisible(find.text('Simpan'));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const MaterialApp(home: ProjectFormPage()));
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      await tester.ensureVisible(find.text('Save'));
      expect(tester.takeException(), isNull);
    }
    addTearDown(() => tester.binding.setSurfaceSize(null));
  });
}
