import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plant_tracker/main.dart';
import 'package:plant_tracker/models/plant.dart';

void main() {
  test('Plant.fromJson reads Django JSON', () {
    final plant = Plant.fromJson({
      'id': 1,
      'name': 'Tomato',
      'category': 'Vegetable',
      'amount': 4,
      'is_indoor': false,
      'planted_on': '2026-11-02',
      'notes': null,
    });
    expect(plant.name, 'Tomato');
    expect(plant.isIndoor, false);
    expect(plant.plantedOn.day, 2);
    expect(plant.notes, isNull);
  });

  testWidgets('form shows errors when empty and a dialog when valid',
      (tester) async {
    await tester.pumpWidget(const PlantTrackerApp());
    await tester.tap(find.text('Add Plant'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Name cannot be empty.'), findsOneWidget);
    expect(find.text('Enter a whole number.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Mint');
    await tester.enterText(find.byType(TextFormField).at(1), '2');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Plant saved!'), findsOneWidget);
    expect(find.text('Name: Mint'), findsOneWidget);
  });
}
