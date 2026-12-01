import 'dart:convert';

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
  static void _check(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  static Future<List<Workshop>> fetchWorkshops({String? category}) async {
    var url = '$baseUrl/api/v1/workshops/';
    if (category != null) {
      url += '?category=${Uri.encodeQueryComponent(category)}';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: const {'Accept': 'application/json'},
    );
    _check(response);
    final List<dynamic> data = jsonDecode(response.body);
    return data
        .map((item) => Workshop.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<String> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/auth/token/'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    _check(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['token'] as String;
  }

  static Future<Workshop> createWorkshop(Workshop workshop, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/v1/workshops/'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(workshop.toJson()),
    );
    _check(response);
    return Workshop.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  static Future<void> deleteWorkshop(int id, String token) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/v1/workshops/$id/'),
      headers: {'Authorization': 'Token $token'},
    );
    _check(response);
  }
}
