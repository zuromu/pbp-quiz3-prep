import 'package:flutter/foundation.dart';

/// Keeps the login token in memory and tells listening widgets when it changes.
class AuthState extends ChangeNotifier {
  String? _token;
  String? _username;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;

  // TODO C1: get a token with ApiService.login, store the token and the
  // username, then tell the listeners.
  Future<void> login(String username, String password) async {
    throw UnimplementedError('TODO C1');
  }

  // TODO C1: forget the token and the username, then tell the listeners.
  void logout() {}
}
