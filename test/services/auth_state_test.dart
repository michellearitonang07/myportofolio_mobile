import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

void main() {
  group('AuthState', () {
    test('login stores the API token and notifies listeners', () async {
      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({'token': 'issued-token'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      final authState = AuthState(client);
      var notifications = 0;
      authState.addListener(() => notifications++);

      await authState.login('student', 'password');

      expect(authState.token, 'issued-token');
      expect(authState.isLoggedIn, isTrue);
      expect(notifications, 1);
    });

    test('logout clears the token and notifies listeners on success', () async {
      String? authorization;
      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        client: MockClient((request) async {
          authorization = request.headers['authorization'];
          return http.Response('', 204);
        }),
      );
      final authState = AuthState(client, initialToken: 'issued-token');
      var notifications = 0;
      authState.addListener(() => notifications++);

      await authState.logout();

      expect(authorization, 'Token issued-token');
      expect(authState.token, isNull);
      expect(authState.isLoggedIn, isFalse);
      expect(notifications, 1);
    });

    test('logout clears the token when the server request fails', () async {
      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        client: MockClient((_) async => http.Response('', 401)),
      );
      final authState = AuthState(client, initialToken: 'expired-token');
      var notifications = 0;
      authState.addListener(() => notifications++);

      await authState.logout();

      expect(authState.token, isNull);
      expect(authState.isLoggedIn, isFalse);
      expect(notifications, 1);
    });

    test('logout clears the token when the network is unavailable', () async {
      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        client: MockClient(
          (request) async =>
              throw http.ClientException('Connection refused', request.url),
        ),
      );
      final authState = AuthState(client, initialToken: 'issued-token');

      await authState.logout();

      expect(authState.token, isNull);
      expect(authState.isLoggedIn, isFalse);
    });

    test('an empty token does not count as a logged-in session', () {
      final authState = AuthState(
        ApiClient(client: MockClient((_) async => http.Response('', 200))),
        initialToken: '',
      );

      expect(authState.token, isEmpty);
      expect(authState.isLoggedIn, isFalse);
    });
  });
}
