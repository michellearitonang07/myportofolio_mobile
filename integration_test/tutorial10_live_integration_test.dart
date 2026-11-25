import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

const liveApiBaseUrl = String.fromEnvironment('T10_LIVE_API_BASE_URL');
const username = String.fromEnvironment('T10_E2E_USERNAME');
const password = String.fromEnvironment('T10_E2E_PASSWORD');
const projectTitle = String.fromEnvironment('T10_E2E_PROJECT_TITLE');

Future<void> _pumpUntil(WidgetTester tester, bool Function() condition) async {
  for (var attempt = 0; attempt < 100 && !condition(); attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

bool _projectListHasResult(WidgetTester tester) {
  return find.byType(ListTile).hitTestable().evaluate().isNotEmpty ||
      find.text('No projects found.').evaluate().isNotEmpty ||
      find.textContaining('Failed to load projects').evaluate().isNotEmpty;
}

String _projectListDiagnostic(WidgetTester tester) {
  final error = find.textContaining('Failed to load projects');
  if (error.evaluate().isNotEmpty) {
    return tester.widget<Text>(error.first).data ?? 'API error';
  }
  if (find.text('No projects found.').evaluate().isNotEmpty) return 'empty';
  if (find.byType(ListTile).hitTestable().evaluate().isNotEmpty) return 'rows';
  return 'still loading';
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('public project list loads from the live Django API', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MyApp(apiClient: ApiClient(baseUrl: liveApiBaseUrl)),
    );

    await tester.tap(find.text('Projects'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _pumpUntil(tester, () => _projectListHasResult(tester));

    expect(find.byType(ProjectListScreen), findsOneWidget);
    expect(
      find.byType(ListTile).hitTestable(),
      findsWidgets,
      reason: 'Live project GET state: ${_projectListDiagnostic(tester)}',
    );
    expect(tester.takeException(), isNull);
  }, skip: liveApiBaseUrl.isEmpty);

  testWidgets(
    'Flutter authenticates and uses the live Django API',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final apiClient = ApiClient(baseUrl: liveApiBaseUrl);
      await tester.pumpWidget(MyApp(apiClient: apiClient));

      await tester.tap(find.text('Projects'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _pumpUntil(tester, () => _projectListHasResult(tester));
      expect(
        find.byType(ListTile).hitTestable(),
        findsWidgets,
        reason: 'Live project GET state: ${_projectListDiagnostic(tester)}',
      );

      await tester.tap(find.byType(ListTile).hitTestable().first);
      await tester.pumpAndSettle();
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      expect(find.text('Project URL'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tambah Proyek'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), username);
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pump();
      await _pumpUntil(
        tester,
        () => find.byType(LoginScreen).evaluate().isEmpty,
      );
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(ProjectFormPage), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), projectTitle);
      await tester.enterText(
        fields.at(1),
        'Temporary end-to-end test project.',
      );
      await tester.enterText(fields.at(2), 'Flutter, Django');
      await tester.enterText(
        fields.at(3),
        'https://example.invalid/tutorial10',
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      await _pumpUntil(
        tester,
        () => find.text('Project created!').evaluate().isNotEmpty,
      );
      expect(find.text('Project created!'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Projects'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _pumpUntil(
        tester,
        () => find.text(projectTitle).evaluate().isNotEmpty,
      );
      expect(find.text(projectTitle), findsOneWidget);

      final authState = tester
          .element(find.byType(ProjectListScreen))
          .read<AuthState>();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Logout'));
      await tester.pump();
      await _pumpUntil(tester, () => !authState.isLoggedIn);
      expect(authState.isLoggedIn, isFalse);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Login'), findsOneWidget);
      await tester.tap(find.text('Add Project'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
    skip:
        liveApiBaseUrl.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        projectTitle.isEmpty,
  );
}
