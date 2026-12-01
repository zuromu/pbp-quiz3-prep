// TODO 8: you will need these imports.
// import 'dart:convert';
// import 'package:http/http.dart' as http;
import 'package:plant_tracker/models/plant.dart';

/// Chrome: http://localhost:8000. Android emulator: http://10.0.2.2:8000.
/// Change it with --dart-define=API_BASE_URL=...
const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

class ApiService {
  // TODO 8: GET $baseUrl/api/v1/plants/ and return the list of plants.
  // Throw an Exception when the status code is not 200.
  static Future<List<Plant>> fetchPlants() async {
    throw UnimplementedError('TODO 8');
  }
}
