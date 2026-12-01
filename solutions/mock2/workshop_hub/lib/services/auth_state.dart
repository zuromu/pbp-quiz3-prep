import 'package:flutter/foundation.dart';
import 'package:workshop_hub/services/api_service.dart';

/// Keeps the login token in memory and tells listening widgets when it changes.
class AuthState extends ChangeNotifier {
  String? _token;
  String? _username;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await ApiService.login(username, password);
    _username = username;
    notifyListeners();
  }

  void logout() {
    _token = null;
    _username = null;
    notifyListeners();
  }
}
