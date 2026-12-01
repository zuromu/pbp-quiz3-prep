import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:plant_tracker/models/plant.dart';

/// Chrome: http://localhost:8000. Android emulator: http://10.0.2.2:8000.
/// Change it with --dart-define=API_BASE_URL=...
const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

class ApiService {
  static Future<List<Plant>> fetchPlants() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/v1/plants/'),
      headers: const {'Accept': 'application/json'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load plants (${response.statusCode})');
    }
    final List<dynamic> data = jsonDecode(response.body);
    return data
        .map((item) => Plant.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
