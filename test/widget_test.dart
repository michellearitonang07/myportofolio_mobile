import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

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

ApiClient testApiClient([
  Future<http.Response> Function(http.Request request)? handler,
]) {
  return ApiClient(
    client: MockClient(handler ?? (_) async => http.Response('[]', 200)),
    baseUrl: 'http://api.test',
  );
}

Widget testApp({
  required Widget home,
  ApiClient? apiClient,
  String? initialToken,
}) {
  final client = apiClient ?? testApiClient();
  return MultiProvider(
    providers: [
      Provider<ApiClient>.value(value: client),
      ChangeNotifierProvider<AuthState>(
        create: (_) => AuthState(client, initialToken: initialToken),
      ),
    ],
    child: MaterialApp(home: home),
  );
}

http.Response jsonResponse(int statusCode, Object body) => http.Response(
  jsonEncode(body),
  statusCode,
  headers: {'content-type': 'application/json'},
);

void main() {
  testWidgets('home retains the portfolio identity and all existing menus', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MyApp(apiClient: testApiClient()));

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

    await tester.pumpWidget(testApp(home: const MyHomePage()));

    for (final menu in portfolioMenus.where(
      (name) =>
          name != 'Projects' &&
          name != 'Tambah Proyek' &&
          name != 'Tambah Edukasi',
    )) {
      final menuFinder = find.text(menu);
      await tester.ensureVisible(menuFinder);
      await tester.tap(menuFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Kamu telah menekan tombol $menu!'), findsOneWidget);
    }
  });

  testWidgets('Projects card opens the public backend project list', (
    WidgetTester tester,
  ) async {
    final client = testApiClient(
      (request) async => jsonResponse(200, [
        {
          'id': 'project-1',
          'title': 'Portfolio API',
          'description': 'A project from Django',
          'tech_stack': 'Flutter, Django',
          'project_url': 'https://example.com/project',
          'project_image_url': '',
        },
      ]),
    );
    await tester.pumpWidget(
      testApp(home: const MyHomePage(), apiClient: client),
    );

    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectListScreen), findsOneWidget);
    expect(find.text('Portfolio API'), findsOneWidget);
    expect(find.textContaining('A project from Django'), findsOneWidget);

    await tester.tap(find.text('Portfolio API'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(find.text('A project from Django'), findsOneWidget);
    expect(find.text('Flutter, Django'), findsOneWidget);
    expect(find.text('https://example.com/project'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('empty project list has a pull-to-refresh empty state', (
    WidgetTester tester,
  ) async {
    var requests = 0;
    final client = testApiClient((request) async {
      requests++;
      return jsonResponse(200, []);
    });
    await tester.pumpWidget(
      testApp(home: const ProjectListScreen(), apiClient: client),
    );
    await tester.pumpAndSettle();

    expect(find.text('No projects found.'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(requests, 1);
  });

  testWidgets('drawer requires login before opening Add Project', (
    WidgetTester tester,
  ) async {
    final client = testApiClient((request) async {
      if (request.url.path.endsWith('/auth/token/')) {
        return jsonResponse(200, {'token': 'test-token'});
      }
      if (request.url.path.endsWith('/auth/logout/')) {
        return http.Response('', 204);
      }
      return jsonResponse(200, []);
    });
    await tester.pumpWidget(
      testApp(home: const MyHomePage(), apiClient: client),
    );

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Add Project'), findsOneWidget);
    expect(find.text('Add Education'), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'test-user');
    await tester.enterText(find.byType(TextFormField).at(1), 'test-password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectFormPage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Logout'), findsWidgets);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Add Project card opens login and keeps the form after login', (
    WidgetTester tester,
  ) async {
    final client = testApiClient((request) async {
      if (request.url.path.endsWith('/auth/token/')) {
        return jsonResponse(200, {'token': 'test-token'});
      }
      return jsonResponse(200, []);
    });
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      testApp(home: const MyHomePage(), apiClient: client),
    );

    await tester.tap(find.text('Tambah Proyek'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'test-user');
    await tester.enterText(find.byType(TextFormField).at(1), 'test-password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(ProjectFormPage), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('Add Education drawer route and form remain available', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(testApp(home: const MyHomePage()));

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Education'));
    await tester.pumpAndSettle();

    expect(find.byType(EducationFormPage), findsOneWidget);
    expect(find.text('Institusi Pendidikan'), findsOneWidget);
    expect(find.text('Program Studi / Fakultas'), findsOneWidget);
    expect(find.text('Jenjang / Gelar'), findsOneWidget);
    expect(find.text('Periode Pendidikan'), findsOneWidget);
  });

  testWidgets('project form validates required fields and project URL', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(testApp(home: const ProjectFormPage()));

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Title cannot be empty!'), findsOneWidget);
    expect(find.text('Description cannot be empty!'), findsOneWidget);
    expect(find.text('Tech stack cannot be empty!'), findsOneWidget);
    expect(find.text('Project URL cannot be empty!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Portfolio App');
    await tester.enterText(fields.at(1), 'A project portfolio.');
    await tester.enterText(fields.at(2), 'Flutter, Django');
    await tester.enterText(fields.at(3), 'javascript:alert(1)');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid HTTP or HTTPS URL.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('valid project is serialized and confirmed after API creation', (
    WidgetTester tester,
  ) async {
    Map<String, dynamic>? sentBody;
    http.Request? sentRequest;
    final client = testApiClient((request) async {
      sentRequest = request;
      sentBody = jsonDecode(request.body) as Map<String, dynamic>;
      return jsonResponse(201, {
        'id': 'server-project-id',
        ...sentBody!,
        'project_image_url': '',
      });
    });
    await tester.binding.setSurfaceSize(const Size(360, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      testApp(
        home: const ProjectFormPage(),
        apiClient: client,
        initialToken: 'test-token',
      ),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Portfolio App');
    await tester.enterText(fields.at(1), 'A personal project portfolio.');
    await tester.enterText(fields.at(2), 'Flutter, Django');
    await tester.enterText(fields.at(3), 'https://example.com/project');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Project created!'), findsOneWidget);
    expect(find.text('Title: Portfolio App'), findsOneWidget);
    expect(find.text('Tech stack: Flutter, Django'), findsOneWidget);
    expect(sentRequest?.method, 'POST');
    expect(sentRequest?.url.path, '/api/v1/projects/');
    expect(sentRequest?.headers['authorization'], 'Token test-token');
    expect(sentBody, isNot(contains('id')));
    expect(sentBody?['tech_stack'], 'Flutter, Django');
    expect(sentBody?['project_url'], 'https://example.com/project');
    expect(sentBody?['project_image_url'], '');

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    for (final field in tester.widgetList<EditableText>(
      find.byType(EditableText),
    )) {
      expect(field.controller.text, isEmpty);
    }
  });

  testWidgets('education form rejects empty and whitespace required fields', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(testApp(home: const EducationFormPage()));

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
  });

  testWidgets('valid education still shows the entered data in a dialog', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(testApp(home: const EducationFormPage()));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Universitas Indonesia');
    await tester.enterText(fields.at(1), 'Sistem Informasi, Fasilkom');
    await tester.enterText(fields.at(2), 'Sarjana Sistem Informasi');
    await tester.enterText(fields.at(3), '2025 — Sekarang');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Edukasi berhasil ditambahkan!'), findsOneWidget);
    expect(
      find.text('Institusi Pendidikan: Universitas Indonesia'),
      findsOneWidget,
    );
    expect(
      find.text('Program Studi / Fakultas: Sistem Informasi, Fasilkom'),
      findsOneWidget,
    );
    expect(
      find.text('Jenjang / Gelar: Sarjana Sistem Informasi'),
      findsOneWidget,
    );
    expect(find.text('Periode Pendidikan: 2025 — Sekarang'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Universitas Indonesia'), findsOneWidget);
  });

  testWidgets('forms continue to scroll at narrow mobile sizes', (
    WidgetTester tester,
  ) async {
    for (final size in [const Size(320, 568), const Size(375, 667)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(testApp(home: const EducationFormPage()));
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      await tester.ensureVisible(find.text('Simpan'));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(testApp(home: const ProjectFormPage()));
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      await tester.ensureVisible(find.text('Save'));
      expect(tester.takeException(), isNull);
    }
    addTearDown(() => tester.binding.setSurfaceSize(null));
  });
}
