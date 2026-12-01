import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/services/api_service.dart';

Future<void> main() async {
  final all = await ApiService.fetchWorkshops();
  print('list: ${all.length}, first price ${all.first.price}');
  final seeds = await ApiService.fetchWorkshops(category: 'Seeds');
  print('seeds: ${seeds.map((w) => w.title).toList()}');
  try {
    await ApiService.login('student', 'wrong');
  } on ApiException catch (e) {
    print('bad login: ${e.statusCode}');
  }
  final token = await ApiService.login('student', 'pbp-quiz3');
  final made = await ApiService.createWorkshop(
    Workshop(title: 'E2E Check', category: 'Seeds', price: 1000.5,
        date: DateTime.now().add(const Duration(days: 3)), capacity: 5, isOnline: true),
    token,
  );
  print('created id ${made.id} host ${made.host} price ${made.price}');
  final others = all.firstWhere((w) => w.host == 'gardener');
  try {
    await ApiService.deleteWorkshop(others.id!, token);
  } on ApiException catch (e) {
    print('delete other: ${e.statusCode}');
  }
  await ApiService.deleteWorkshop(made.id!, token);
  print('delete mine: ok');
  try {
    await ApiService.createWorkshop(
      Workshop(title: 'x', category: 'Seeds', price: 1, date: DateTime(2020), capacity: 500, isOnline: false), token);
  } on ApiException catch (e) {
    print('bad create: ${e.statusCode} ${e.body}');
  }
}
