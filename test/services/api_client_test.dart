import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

http.Response _jsonResponse(int statusCode, Object body) => http.Response(
  jsonEncode(body),
  statusCode,
  headers: {'content-type': 'application/json'},
);

void main() {
  group('ApiClient', () {
    test(
      'gets projects publicly and maps snake-case JSON to Project',
      () async {
        http.Request? sentRequest;
        final client = ApiClient(
          baseUrl: 'https://api.example.test/',
          client: MockClient((request) async {
            sentRequest = request;
            return _jsonResponse(200, [
              {
                'id': 'project-id',
                'title': 'Portfolio',
                'description': 'A portfolio project.',
                'tech_stack': 'Flutter, Django',
                'project_url': 'https://example.test/project',
                'project_image_url': null,
              },
            ]);
          }),
        );

        final projects = await client.getProjects();

        expect(sentRequest?.method, 'GET');
        expect(
          sentRequest?.url.toString(),
          'https://api.example.test/api/v1/projects/',
        );
        expect(sentRequest?.headers['authorization'], isNull);
        expect(projects, hasLength(1));
        expect(projects.single.id, 'project-id');
        expect(projects.single.techStack, 'Flutter, Django');
        expect(projects.single.projectImageUrl, isEmpty);
      },
    );

    test('gets experiences publicly and maps the serializer fields', () async {
      http.Request? sentRequest;
      final client = ApiClient(
        baseUrl: 'https://api.example.test/',
        client: MockClient((request) async {
          sentRequest = request;
          return _jsonResponse(200, [
            {
              'id': 'experience-id',
              'title': 'Research Assistant',
              'description': 'Supported a usability study.',
              'category': 'research',
              'category_label': 'Penelitian',
              'thumbnail': 'https://example.test/research.png',
              'started_at': '2025-01-02T03:04:05Z',
              'ended_at': null,
              'is_ongoing': true,
              'star_count': 3,
              'is_starred': false,
              'starred_by_names': 'Ari, Bima',
            },
          ]);
        }),
      );

      final experiences = await client.getExperiences();

      expect(sentRequest?.method, 'GET');
      expect(
        sentRequest?.url.toString(),
        'https://api.example.test/api/v1/experiences/',
      );
      expect(sentRequest?.headers['authorization'], isNull);
      expect(experiences, hasLength(1));
      expect(experiences.single.id, 'experience-id');
      expect(experiences.single.categoryLabel, 'Penelitian');
      expect(experiences.single.thumbnail, 'https://example.test/research.png');
      expect(experiences.single.startedAt, DateTime.utc(2025, 1, 2, 3, 4, 5));
      expect(experiences.single.isOngoing, isTrue);
      expect(experiences.single.starCount, 3);
      expect(experiences.single.starredByNames, 'Ari, Bima');
    });

    test('posts generated JSON with the token Authorization header', () async {
      http.Request? sentRequest;
      Map<String, dynamic>? sentBody;
      final client = ApiClient(
        baseUrl: 'https://api.example.test/',
        client: MockClient((request) async {
          sentRequest = request;
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse(201, {'id': 'server-id', ...sentBody!});
        }),
      );

      final created = await client.createProject(
        const Project(
          id: 'client-id',
          title: 'Portfolio',
          description: 'A portfolio project.',
          techStack: 'Flutter, Django',
          projectUrl: 'https://example.test/project',
        ),
        token: 'secret-token',
      );

      expect(sentRequest?.method, 'POST');
      expect(
        sentRequest?.url.toString(),
        'https://api.example.test/api/v1/projects/',
      );
      expect(sentRequest?.headers['authorization'], 'Token secret-token');
      expect(
        sentRequest?.headers['content-type'],
        contains('application/json'),
      );
      expect(sentBody, isNot(contains('id')));
      expect(sentBody?['tech_stack'], 'Flutter, Django');
      expect(created.id, 'server-id');
    });

    test('creates an experience with token and only writable fields', () async {
      http.Request? sentRequest;
      Map<String, dynamic>? sentBody;
      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        client: MockClient((request) async {
          sentRequest = request;
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse(201, {
            'id': 'server-experience-id',
            ...sentBody!,
            'category_label': 'Penelitian',
            'started_at': '2025-01-02T03:04:05Z',
            'is_ongoing': false,
            'star_count': 0,
            'is_starred': false,
            'starred_by_names': '',
          });
        }),
      );

      final created = await client.createExperience(
        Experience(
          id: 'client-id',
          title: 'Research Assistant',
          description: 'Supported a usability study.',
          category: 'research',
          categoryLabel: 'Should not be sent',
          thumbnail: 'https://example.test/research.png',
          startedAt: DateTime.utc(2024),
          endedAt: DateTime.utc(2025, 1, 2, 3, 4, 5),
          isOngoing: true,
          starCount: 9,
          isStarred: true,
          starredByNames: 'Should not be sent',
        ),
        token: 'secret-token',
      );

      expect(sentRequest?.method, 'POST');
      expect(sentRequest?.url.path, '/api/v1/experiences/');
      expect(sentRequest?.headers['authorization'], 'Token secret-token');
      expect(sentBody, {
        'title': 'Research Assistant',
        'description': 'Supported a usability study.',
        'category': 'research',
        'thumbnail': 'https://example.test/research.png',
        'ended_at': '2025-01-02T03:04:05.000Z',
      });
      expect(created.id, 'server-experience-id');
      expect(created.categoryLabel, 'Penelitian');
    });

    test('obtains a token from the login endpoint', () async {
      http.Request? sentRequest;
      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        client: MockClient((request) async {
          sentRequest = request;
          return _jsonResponse(200, {'token': 'issued-token'});
        }),
      );

      final token = await client.obtainToken('student', 'password');

      expect(sentRequest?.url.path, '/api/v1/auth/token/');
      expect(sentRequest?.headers['authorization'], isNull);
      expect(jsonDecode(sentRequest!.body), {
        'username': 'student',
        'password': 'password',
      });
      expect(token, 'issued-token');
    });

    test('logs out with the token header and accepts 204 responses', () async {
      http.Request? sentRequest;
      final client = ApiClient(
        client: MockClient((request) async {
          sentRequest = request;
          return http.Response('', 204);
        }),
        baseUrl: 'https://api.example.test',
      );

      await client.logout(token: 'issued-token');

      expect(sentRequest?.url.path, '/api/v1/auth/logout/');
      expect(sentRequest?.headers['authorization'], 'Token issued-token');
    });

    test('converts DRF validation errors into ApiException', () async {
      final client = ApiClient(
        client: MockClient(
          (_) async => _jsonResponse(400, {
            'title': ['This field is required.'],
          }),
        ),
        baseUrl: 'https://api.example.test',
      );

      await expectLater(
        client.getProjects(),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 400)
              .having(
                (error) => error.message,
                'message',
                'title: This field is required.',
              ),
        ),
      );
    });

    test(
      'uses safe messages for unauthorized and forbidden responses',
      () async {
        for (final response in [
          (401, 'Your session has expired. Please log in again.'),
          (403, 'You do not have permission to perform this action.'),
        ]) {
          final client = ApiClient(
            client: MockClient(
              (_) async => http.Response(
                '<html>Internal server details</html>',
                response.$1,
                headers: {'content-type': 'text/html'},
              ),
            ),
            baseUrl: 'https://api.example.test',
          );

          await expectLater(
            client.getProjects(),
            throwsA(
              isA<ApiException>()
                  .having(
                    (error) => error.statusCode,
                    'statusCode',
                    response.$1,
                  )
                  .having((error) => error.message, 'message', response.$2),
            ),
          );
        }
      },
    );

    test('converts network failures into a friendly ApiException', () async {
      final client = ApiClient(
        client: MockClient(
          (request) async =>
              throw http.ClientException('Connection refused', request.url),
        ),
        baseUrl: 'https://api.example.test',
      );

      await expectLater(
        client.getProjects(),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', isNull)
              .having((error) => error.isNetworkError, 'isNetworkError', true)
              .having(
                (error) => error.message,
                'message',
                contains('Check your connection'),
              ),
        ),
      );
    });
  });
}
