import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';

class ApiException implements Exception {
  const ApiException(
    this.statusCode,
    this.message, {
    this.isNetworkError = false,
  });

  final int? statusCode;
  final String message;
  final bool isNetworkError;

  @override
  String toString() => statusCode == null
      ? 'ApiException(network): $message'
      : 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) {
    final normalizedBase = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Future<List<Project>> getProjects() async {
    final response = await _send(
      () => _client.get(
        _uri('/api/v1/projects/'),
        headers: const {'Accept': 'application/json'},
      ),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Experience>> getExperiences() async {
    final response = await _send(
      () => _client.get(
        _uri('/api/v1/experiences/'),
        headers: const {'Accept': 'application/json'},
      ),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Experience.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final response = await _send(
      () => _client.post(
        _uri('/api/v1/projects/'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Token $token',
        },
        body: jsonEncode(project.toJson()),
      ),
    );
    _ensureSuccess(response);
    return Project.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final response = await _send(
      () => _client.post(
        _uri('/api/v1/experiences/'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Token $token',
        },
        body: jsonEncode(experience.toJson()),
      ),
    );
    _ensureSuccess(response);
    return Experience.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _send(
      () => _client.post(
        _uri('/api/v1/auth/token/'),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({'username': username, 'password': password}),
      ),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['token'] as String;
  }

  Future<void> logout({required String token}) async {
    final response = await _send(
      () => _client.post(
        _uri('/api/v1/auth/logout/'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Token $token',
        },
      ),
    );
    _ensureSuccess(response);
  }

  Future<http.Response> _send(
    Future<http.Response> Function() sendRequest,
  ) async {
    try {
      return await sendRequest();
    } on Exception {
      throw const ApiException(
        null,
        'Could not reach the server. Check your connection and try again.',
        isNetworkError: true,
      );
    }
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, _errorMessage(response));
  }

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      final message = _flattenError(decoded);
      if (message.isNotEmpty) return message;
    } on FormatException {
      // Do not surface raw HTML or a server traceback to the user.
    }

    return switch (response.statusCode) {
      400 => 'The submitted data is invalid.',
      401 => 'Your session has expired. Please log in again.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested resource was not found.',
      >= 500 => 'The server could not process the request. Try again later.',
      _ => 'The request failed (HTTP ${response.statusCode}).',
    };
  }

  String _flattenError(Object? value) {
    if (value == null) return '';
    if (value is String) return value.trim();
    if (value is List) {
      return value
          .map(_flattenError)
          .where((item) => item.isNotEmpty)
          .join(' ');
    }
    if (value is Map) {
      final detail = value['detail'];
      if (detail is String && detail.trim().isNotEmpty) return detail.trim();
      return value.entries
          .map((entry) {
            final message = _flattenError(entry.value);
            return message.isEmpty ? '' : '${entry.key}: $message';
          })
          .where((item) => item.isNotEmpty)
          .join(' ');
    }
    return value.toString();
  }
}
