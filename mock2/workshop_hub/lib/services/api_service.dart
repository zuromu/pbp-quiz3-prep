// TODO B: you will need these imports.
// import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:workshop_hub/models/workshop.dart';

/// Chrome: http://localhost:8000. Android emulator: http://10.0.2.2:8000.
/// Change it with --dart-define=API_BASE_URL=...
const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

/// Thrown when the server answers with a status code that is not 2xx.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'ApiException($statusCode): $body';
}

class ApiService {
  /// Call this after every request. It throws an ApiException when the
  /// status code is not 2xx.
  static void _check(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  // TODO B1: GET /api/v1/workshops/ . When category is not null, add
  // ?category=<category> to the URL. Return a List<Workshop>.
  static Future<List<Workshop>> fetchWorkshops({String? category}) async {
    throw UnimplementedError('TODO B1');
  }

  // TODO B2: POST /api/v1/auth/token/ with a JSON body
  // {"username": ..., "password": ...}. Return the "token" from the answer.
  static Future<String> login(String username, String password) async {
    throw UnimplementedError('TODO B2');
  }

  // TODO B3: POST /api/v1/workshops/ with workshop.toJson() as the JSON body
  // and the header Authorization: Token <token>. Return the created Workshop.
  static Future<Workshop> createWorkshop(Workshop workshop, String token) async {
    throw UnimplementedError('TODO B3');
  }

  // TODO B4: DELETE /api/v1/workshops/<id>/ with the Authorization header.
  static Future<void> deleteWorkshop(int id, String token) async {
    throw UnimplementedError('TODO B4');
  }
}
