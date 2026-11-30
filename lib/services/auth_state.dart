import 'package:flutter/foundation.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;

  final ApiClient _apiClient;
  String? _token;

  String? get token => _token;
  bool get isLoggedIn => _token?.isNotEmpty ?? false;

  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
    notifyListeners();
  }

  Future<void> logout() async {
    final current = _token;
    if (current == null || current.isEmpty) return;

    try {
      await _apiClient.logout(token: current);
    } on ApiException {
      // Clear the local session even if the server rejects logout.
    } finally {
      _token = null;
      notifyListeners();
    }
  }
}
