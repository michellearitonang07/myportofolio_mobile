import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form_screen.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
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
          name != 'Experience' &&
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

  testWidgets('Experience card opens a public list and complete detail view', (
    WidgetTester tester,
  ) async {
    http.Request? listRequest;
    final client = testApiClient((request) async {
      listRequest = request;
      return jsonResponse(200, [
        {
          'id': 'experience-1',
          'title': 'Research Assistant',
          'description': 'Supported a usability study.',
          'category': 'research',
          'category_label': 'Penelitian',
          'thumbnail': null,
          'started_at': '2025-01-02T03:04:05Z',
          'ended_at': null,
          'is_ongoing': true,
          'star_count': 3,
          'is_starred': false,
          'starred_by_names': 'Ari, Bima',
        },
      ]);
    });
    await tester.pumpWidget(
      testApp(home: const MyHomePage(), apiClient: client),
    );

    await tester.tap(find.text('Experience'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceListScreen), findsOneWidget);
    expect(find.text('Research Assistant'), findsOneWidget);
    expect(listRequest?.method, 'GET');
    expect(listRequest?.url.path, '/api/v1/experiences/');
    expect(listRequest?.headers['authorization'], isNull);

    await tester.tap(find.text('Research Assistant'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceDetailScreen), findsOneWidget);
    expect(find.text('Label kategori'), findsOneWidget);
    expect(find.text('Penelitian'), findsOneWidget);
    expect(find.text('Tidak tersedia'), findsNWidgets(2));
    expect(find.text('Masih berlangsung'), findsOneWidget);
    expect(find.text('Ya'), findsOneWidget);
    expect(find.text('Jumlah bintang'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Pemberi bintang'), findsOneWidget);
    expect(find.text('Ari, Bima'), findsOneWidget);
  });

  testWidgets('Experience drawer destination is public', (
    WidgetTester tester,
  ) async {
    var listRequests = 0;
    final client = testApiClient((request) async {
      if (request.url.path == '/api/v1/experiences/') listRequests++;
      return jsonResponse(200, []);
    });
    await tester.pumpWidget(
      testApp(home: const MyHomePage(), apiClient: client),
    );

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Experience'));
    await tester.pumpAndSettle();

    expect(find.byType(ExperienceListScreen), findsOneWidget);
    expect(find.text('Belum ada Experience.'), findsOneWidget);
    expect(listRequests, 1);
  });

  testWidgets('Experience form validates required title and description', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(testApp(home: const ExperienceFormScreen()));

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Judul wajib diisi.'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('Experience create logs in, posts, then refreshes the list', (
    WidgetTester tester,
  ) async {
    var listRequests = 0;
    http.Request? createRequest;
    Map<String, dynamic>? createBody;
    final client = testApiClient((request) async {
      if (request.url.path.endsWith('/auth/token/')) {
        return jsonResponse(200, {'token': 'experience-token'});
      }
      if (request.url.path == '/api/v1/experiences/' &&
          request.method == 'GET') {
        listRequests++;
        return jsonResponse(
          200,
          listRequests == 1
              ? []
              : [
                  {
                    'id': 'experience-new',
                    'title': 'UX Research Assistant',
                    'description': 'Interviewed and tested with users.',
                    'category': 'full-time',
                    'category_label': 'Penuh waktu',
                    'thumbnail': null,
                    'started_at': '2026-11-30T03:04:05Z',
                    'ended_at': null,
                    'is_ongoing': true,
                    'star_count': 0,
                    'is_starred': false,
                    'starred_by_names': '',
                  },
                ],
        );
      }
      createRequest = request;
      createBody = jsonDecode(request.body) as Map<String, dynamic>;
      return jsonResponse(201, {
        'id': 'experience-new',
        ...createBody!,
        'category_label': 'Penuh waktu',
        'started_at': '2026-11-30T03:04:05Z',
        'is_ongoing': true,
        'star_count': 0,
        'is_starred': false,
        'starred_by_names': '',
      });
    });
    await tester.binding.setSurfaceSize(const Size(390, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      testApp(home: const MyHomePage(), apiClient: client),
    );

    await tester.tap(find.text('Experience'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Experience'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    final loginFields = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(loginFields.at(0), 'student');
    await tester.enterText(loginFields.at(1), 'password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceFormScreen), findsOneWidget);

    final formFields = find.byType(TextFormField);
    await tester.enterText(formFields.at(0), 'UX Research Assistant');
    await tester.enterText(
      formFields.at(1),
      'Interviewed and tested with users.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Experience berhasil disimpan'), findsOneWidget);
    expect(createRequest?.method, 'POST');
    expect(createRequest?.url.path, '/api/v1/experiences/');
    expect(createRequest?.headers['authorization'], 'Token experience-token');
    expect(createBody, {
      'title': 'UX Research Assistant',
      'description': 'Interviewed and tested with users.',
      'category': 'full-time',
      'thumbnail': null,
      'ended_at': null,
    });

    await tester.tap(find.text('Kembali ke daftar'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceListScreen), findsOneWidget);
    expect(find.text('UX Research Assistant'), findsOneWidget);
    expect(listRequests, 2);
  });

  testWidgets('expired Experience token can be renewed and submitted again', (
    WidgetTester tester,
  ) async {
    var createRequests = 0;
    var logoutRequests = 0;
    final client = testApiClient((request) async {
      if (request.url.path.endsWith('/auth/logout/')) {
        logoutRequests++;
        return jsonResponse(403, {'detail': 'Invalid token.'});
      }
      if (request.url.path.endsWith('/auth/token/')) {
        return jsonResponse(200, {'token': 'renewed-experience-token'});
      }
      if (request.method == 'GET') return jsonResponse(200, []);
      createRequests++;
      if (createRequests == 1) {
        return jsonResponse(401, {'detail': 'Invalid token.'});
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return jsonResponse(201, {
        'id': 'experience-after-renewal',
        ...body,
        'category_label': 'Penuh waktu',
        'started_at': '2026-11-30T03:04:05Z',
        'is_ongoing': true,
        'star_count': 0,
        'is_starred': false,
        'starred_by_names': '',
      });
    });
    final app = testApp(
      home: const ExperienceListScreen(),
      apiClient: client,
      initialToken: 'expired-experience-token',
    );
    await tester.binding.setSurfaceSize(const Size(390, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app);
    final authState = tester
        .element(find.byType(ExperienceListScreen))
        .read<AuthState>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Experience'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'UX Research Assistant');
    await tester.enterText(fields.at(1), 'Interviewed and tested with users.');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(authState.token, isNull);
    expect(createRequests, 1);
    expect(logoutRequests, 1);

    final loginFields = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(loginFields.at(0), 'student');
    await tester.enterText(loginFields.at(1), 'password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceFormScreen), findsOneWidget);
    expect(authState.token, 'renewed-experience-token');
    expect(createRequests, 1);
    expect(
      find.text('Sesi berakhir. Silakan masuk kembali sebelum mencoba.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(createRequests, 2);
    expect(find.text('Experience berhasil disimpan'), findsOneWidget);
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

  testWidgets('expired project token clears session and requests login', (
    WidgetTester tester,
  ) async {
    var createRequests = 0;
    var logoutRequests = 0;
    final client = testApiClient((request) async {
      if (request.url.path.endsWith('/auth/logout/')) {
        logoutRequests++;
        return jsonResponse(403, {'detail': 'Invalid token.'});
      }
      if (request.url.path.endsWith('/auth/token/')) {
        return jsonResponse(200, {'token': 'renewed-token'});
      }
      createRequests++;
      return jsonResponse(401, {'detail': 'Invalid token.'});
    });
    await tester.pumpWidget(
      testApp(
        home: const ProjectFormPage(),
        apiClient: client,
        initialToken: 'expired-token',
      ),
    );
    final authState = tester
        .element(find.byType(ProjectFormPage))
        .read<AuthState>();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Portfolio App');
    await tester.enterText(fields.at(1), 'A personal project portfolio.');
    await tester.enterText(fields.at(2), 'Flutter, Django');
    await tester.enterText(fields.at(3), 'https://example.com/project');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(authState.token, isNull);
    expect(createRequests, 1);
    expect(logoutRequests, 1);

    final loginFields = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(loginFields.at(0), 'student');
    await tester.enterText(loginFields.at(1), 'password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(authState.token, 'renewed-token');
    expect(
      find.text('Session expired. Log in and try submitting again.'),
      findsOneWidget,
    );
    expect(createRequests, 1);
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
