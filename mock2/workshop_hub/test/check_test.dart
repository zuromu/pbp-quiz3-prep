import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/add_workshop_page.dart';
import 'package:workshop_hub/screens/login_page.dart';
import 'package:workshop_hub/services/auth_state.dart';

Widget wrap(Widget page) => ChangeNotifierProvider(
      create: (_) => AuthState(),
      child: MaterialApp(home: page),
    );

void main() {
  test('Workshop.fromJson reads Django JSON (price is a string)', () {
    final w = Workshop.fromJson({
      'id': 3,
      'title': 'Saving Chili Seeds',
      'category': 'Seeds',
      'price': '15000.00',
      'date': '2027-01-23',
      'capacity': 15,
      'is_online': false,
      'description': '',
      'host': 'gardener',
    });
    expect(w.id, 3);
    expect(w.price, 15000.0);
    expect(w.date.month, 1);
    expect(w.host, 'gardener');
  });

  test('Workshop.toJson sends what the API expects', () {
    final json = Workshop(
      title: 'Herb Spiral',
      category: 'Planting',
      price: 5000.5,
      date: DateTime(2027, 3, 4),
      capacity: 10,
      isOnline: true,
    ).toJson();
    expect(json['price'], '5000.50');
    expect(json['date'], '2027-03-04');
    expect(json['is_online'], true);
    expect(json.containsKey('id'), false);
    expect(json.containsKey('host'), false);
  });

  testWidgets('login form checks empty fields', (tester) async {
    await tester.pumpWidget(wrap(const LoginPage()));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Username cannot be empty.'), findsOneWidget);
    expect(find.text('Password cannot be empty.'), findsOneWidget);
  });

  testWidgets('add form shows every error message', (tester) async {
    await tester.pumpWidget(wrap(const AddWorkshopPage()));
    await tester.enterText(find.byType(TextFormField).at(1), '-5');
    await tester.enterText(find.byType(TextFormField).at(2), '500');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Title cannot be empty.'), findsOneWidget);
    expect(find.text('Enter a valid price.'), findsOneWidget);
    expect(find.text('Capacity must be between 1 and 100.'), findsOneWidget);
  });

  testWidgets('add form asks for a date when the fields are valid',
      (tester) async {
    await tester.pumpWidget(wrap(const AddWorkshopPage()));
    await tester.enterText(find.byType(TextFormField).at(0), 'Herb Spiral');
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.enterText(find.byType(TextFormField).at(2), '10');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Please pick a date.'), findsOneWidget);
  });
}
