import 'package:plant_tracker/services/api_service.dart';

Future<void> main() async {
  final plants = await ApiService.fetchPlants();
  print('plants: ${plants.map((p) => '${p.name} ${p.plantedOn.year} ${p.notes}').join(' | ')}');
}
