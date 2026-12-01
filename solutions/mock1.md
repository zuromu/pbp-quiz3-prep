---
title: "Mock 1 solution"
parent: Solutions
nav_order: 1
---

{% raw %}
# Mock 1 solution: Plant Tracker

Try [Mock 1](../mock1/SOAL.md) first. This page explains each part, then shows all the code.

[Download all solutions (zip)](../downloads/solutions.zip){: .btn .btn-primary }

Checked on Flutter 3.47.9: `flutter analyze` says "No issues found!", `flutter test` passes 2 tests, and `ApiService.fetchPlants()` reads all 5 plants from the running backend.

## How each part works

**Part A (home).** `items` is a `static const` list of `MenuItem(name, icon, color)`. `GridView.count(crossAxisCount: 3)` sits inside a `Column`, so it needs `shrinkWrap: true` and `primary: false`, or Flutter complains about unbounded height. `ItemCard` uses `Material(color: item.color)` with an `InkWell` for the tap ripple. The SnackBar uses `..hideCurrentSnackBar()..showSnackBar(...)` so quick taps do not queue up.

**Part B (form).** A `GlobalKey<FormState>` goes on the `Form`. Each `TextFormField` saves its value in `onChanged` and checks it in `validator`, which returns the error text or `null`. The amount uses `int.tryParse`, which gives `null` for "abc", so one check covers "not a number". The dropdown and checkbox are not validated, they always have a value. `SingleChildScrollView` stops the overflow when the keyboard opens.

**Dialog.** `showDialog` gets its own `builder` context. `Navigator.pop(context)` with **that** context closes only the dialog. The OK button also calls `reset()` and puts the dropdown and checkbox back with `setState`, because `reset()` only resets fields that have an `initialValue`.

**Part C (navigation).** Drawer items use `pushReplacement`, so opening pages from the drawer does not stack them up. Home cards use `push`, so the Back arrow returns home. That difference is the usual reflective question.

**Part D (API).** `fromJson` is a `factory` constructor. `DateTime.parse` reads `"2026-11-02"`, and `notes` is `String?` because Django sends `null`. The Future is made once in `initState`. Making it in `build` would send a new request on every rebuild. Retry calls `setState` with a new Future, so the `FutureBuilder` shows the spinner again.

## Solution code

### `lib/main.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/screens/home_page.dart';

void main() {
  runApp(const PlantTrackerApp());
}

class PlantTrackerApp extends StatelessWidget {
  const PlantTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plant Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const HomePage(),
    );
  }
}
```

### `lib/models/plant.dart`

```dart
class Plant {
  final int id;
  final String name;
  final String category;
  final int amount;
  final bool isIndoor;
  final DateTime plantedOn;
  final String? notes;

  Plant({
    required this.id,
    required this.name,
    required this.category,
    required this.amount,
    required this.isIndoor,
    required this.plantedOn,
    this.notes,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: json['id'] as int,
      name: json['name'] as String,
      category: json['category'] as String,
      amount: json['amount'] as int,
      isIndoor: json['is_indoor'] as bool,
      plantedOn: DateTime.parse(json['planted_on'] as String),
      notes: json['notes'] as String?,
    );
  }
}
```

### `lib/screens/add_plant_page.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/widgets/left_drawer.dart';

class AddPlantPage extends StatefulWidget {
  const AddPlantPage({super.key});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _categories = ['Vegetable', 'Fruit', 'Herb', 'Flower'];

  String _name = '';
  int _amount = 0;
  String _category = 'Vegetable';
  bool _isIndoor = false;
  String _notes = '';

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Plant saved!'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name: $_name'),
              Text('Amount: $_amount'),
              Text('Category: $_category'),
              Text('Indoor: ${_isIndoor ? 'Yes' : 'No'}'),
              Text('Notes: ${_notes.isEmpty ? '-' : _notes}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _formKey.currentState!.reset();
              setState(() {
                _category = 'Vegetable';
                _isIndoor = false;
              });
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Plant'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Example: Tomato',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _name = value.trim()),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name cannot be empty.';
                  }
                  if (value.trim().length > 50) {
                    return 'Name must be at most 50 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: 'How many plants?',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) =>
                    setState(() => _amount = int.tryParse(value) ?? 0),
                validator: (value) {
                  final amount = int.tryParse(value ?? '');
                  if (amount == null) return 'Enter a whole number.';
                  if (amount < 1) return 'Amount must be at least 1.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 4),
              CheckboxListTile(
                title: const Text('Grown indoors'),
                value: _isIndoor,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) =>
                    setState(() => _isIndoor = value ?? false),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onChanged: (value) => setState(() => _notes = value.trim()),
                validator: (value) {
                  if (value != null && value.length > 200) {
                    return 'Notes must be at most 200 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                onPressed: _save,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### `lib/screens/home_page.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/widgets/item_card.dart';
import 'package:plant_tracker/widgets/left_drawer.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<MenuItem> items = [
    MenuItem('My Plants', Icons.list_alt, Colors.green),
    MenuItem('Add Plant', Icons.add_circle, Colors.blue),
    MenuItem('Logout', Icons.logout, Colors.red),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Tracker'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('What do you want to do today?'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              primary: false,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: items.map((item) => ItemCard(item)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
```

### `lib/screens/plant_list_page.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/models/plant.dart';
import 'package:plant_tracker/services/api_service.dart';
import 'package:plant_tracker/widgets/left_drawer.dart';

class PlantListPage extends StatefulWidget {
  const PlantListPage({super.key});

  @override
  State<PlantListPage> createState() => _PlantListPageState();
}

class _PlantListPageState extends State<PlantListPage> {
  late Future<List<Plant>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchPlants();
  }

  void _reload() {
    setState(() {
      _future = ApiService.fetchPlants();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Plants'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Plant>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Could not load plants.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _reload,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final plants = snapshot.data ?? [];
          if (plants.isEmpty) {
            return const Center(child: Text('No plants yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: plants.length,
            itemBuilder: (context, index) {
              final plant = plants[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    plant.isIndoor ? Icons.home : Icons.wb_sunny,
                    color: Colors.green,
                  ),
                  title: Text(plant.name),
                  subtitle: Text(
                    '${plant.category} · planted '
                    '${plant.plantedOn.toIso8601String().substring(0, 10)}',
                  ),
                  trailing: Text(
                    'x${plant.amount}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

### `lib/services/api_service.dart`

```dart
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
```

### `lib/widgets/item_card.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/screens/add_plant_page.dart';
import 'package:plant_tracker/screens/plant_list_page.dart';

class MenuItem {
  final String name;
  final IconData icon;
  final Color color;

  const MenuItem(this.name, this.icon, this.color);
}

class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('You pressed the ${item.name} button!')),
            );

          if (item.name == 'Add Plant') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddPlantPage()),
            );
          } else if (item.name == 'My Plants') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PlantListPage()),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: Colors.white, size: 32),
              const SizedBox(height: 6),
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### `lib/widgets/left_drawer.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:plant_tracker/screens/add_plant_page.dart';
import 'package:plant_tracker/screens/home_page.dart';
import 'package:plant_tracker/screens/plant_list_page.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.green),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plant Tracker',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Keep track of everything you grow.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Plant'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AddPlantPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('My Plants'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const PlantListPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
```

### `pubspec.yaml`

```yaml
name: plant_tracker
description: "A new Flutter project."
publish_to: 'none'
version: 0.1.0+1

environment:
  sdk: ^3.13.7

dependencies:
  flutter:
    sdk: flutter
  http: ^1.6.0
  material_ui: ^1.11.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
```

### `test/plant_test.dart`

```dart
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
```

{% endraw %}
