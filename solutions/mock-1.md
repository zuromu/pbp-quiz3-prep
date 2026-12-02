---
title: "Mock 1 solution"
parent: Solutions
nav_order: 1
---

{% raw %}
# Mock 1 solution: Plant Tracker

Try [Mock 1](../mock1/SOAL.md) first. This page goes through every TODO: where it comes from in the tutorials, the steps, the key code, why it works, the usual mistakes and how to check it. The full code of every file is at the bottom.

[Download all solutions (zip)](../downloads/solutions.zip){: .btn .btn-primary } [Back to the soal](../mock1/SOAL.md){: .btn }

Checked on Flutter 3.47.9: `flutter analyze` says "No issues found!", `flutter test` passes 2 tests, and `ApiService.fetchPlants()` reads all 5 plants from the running backend.

## Where each TODO comes from

| TODO | Points | Topic | Where to look it up |
|---|---|---|---|
| 1 | 5 | Menu items + `GridView.count` | Tutorial 08: "Creating the Action Button Menu (ItemCard)", Step 1 and 2, and "Assembling MyHomePage" |
| 2 | 10 | Card color + SnackBar | Tutorial 08: "Creating the Action Button Menu (ItemCard)", Step 3 "Implement ItemCard with SnackBar Feedback" |
| 3 | 20 | Form + 5 inputs + validators | Tutorial 09: "Forms" and "Form and input widgets", steps 3 to 7. Assignment 8 (your Experience form) |
| 4 | 15 | Validate + AlertDialog | Tutorial 09: "Form and input widgets" step 8 and "Displaying data" |
| 5 | 10 | Drawer with `pushReplacement` | Tutorial 09: "Drawer", steps 1 to 6, and "Navigation" |
| 6 | 5 | Card opens a page with `push` | Tutorial 09: "Navigation on a button" |
| 7 | 8 | `fromJson` by hand | Tutorial 10: Step 2.3 "Align the Project Model with Tutorial 07's API Schema" (the tutorial uses json_serializable, the quiz needs it by hand) |
| 8 | 7 | `http.get` + status check | Tutorial 10: Step 3.1 "Create lib/services/api_client.dart" (`getProjects()`) |
| 9 | 15 | `FutureBuilder` in `initState` | Tutorial 10: Step 3.2 "Fetch Projects in ProjectListScreen". Assignment 9 (your experience list) |
| 10 | 5 | Clean up | Tutorial 08: "Code Quality Check with flutter analyze". Tutorial 09 note: no TODO comments left |

Good order in the quiz: 1, 2, 5, 6 (quick, 30 points), then 3 and 4 (35 points), then 7, 8, 9 (30 points), then 10.

---

## TODO 1: menu items and grid (5)

**Steps**
1. In `home_page.dart`, fill the `items` list with three `MenuItem(name, icon, color)`.
2. Under the welcome card, add a `GridView.count` with `crossAxisCount: 3` whose children are `items.map((item) => ItemCard(item)).toList()`.

**Key code**

```dart
static const List<MenuItem> items = [
  MenuItem('My Plants', Icons.list_alt, Colors.green),
  MenuItem('Add Plant', Icons.add_circle, Colors.blue),
  MenuItem('Logout', Icons.logout, Colors.red),
];

GridView.count(
  primary: false,
  shrinkWrap: true,
  crossAxisCount: 3,
  mainAxisSpacing: 10,
  crossAxisSpacing: 10,
  children: items.map((item) => ItemCard(item)).toList(),
),
```

**Why:** a `GridView` scrolls by itself. Inside a `Column` it has no height limit, so `shrinkWrap: true` makes it only as tall as its children, and `primary: false` stops it from fighting the page scroll. This is the same as Tutorial 08's MyHomePage.

**Usual mistakes**
- Same color on two cards (the soal says different colors).
- No `shrinkWrap`: error "Vertical viewport was given unbounded height".

**Check:** hot restart, you see three colored cards in one row.

## TODO 2: card color and SnackBar (10)

**Steps**
1. In `ItemCard.build`, use `Material(color: item.color, ...)`.
2. Put an `InkWell` inside it, and in `onTap` show the SnackBar.

**Key code**

```dart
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
    },
    child: ...icon and name...,
  ),
);
```

**Why:** `Material` gives the background and lets the `InkWell` ripple show. The `..` (cascade) calls two methods on the same `ScaffoldMessenger`: first hide the old SnackBar, then show the new one, so fast taps do not queue up.

**Usual mistakes**
- Text not exactly "You pressed the Logout button!" (capital Y, the item name, the `!`).
- `Container(color: ...)` with `InkWell` on top: the ripple is hidden. Use `Material`.

**Check:** tap each card, the right text shows at the bottom.

## TODO 3: the form (20)

**Steps**
1. Add `final _formKey = GlobalKey<FormState>();` in the State class and `key: _formKey` on the `Form`.
2. The `Form`'s child is a `SingleChildScrollView` with a `Column` (so the keyboard does not cause an overflow).
3. Add the five inputs in order. Each one saves its value with `onChanged: (value) => setState(() => _name = value.trim())`.
4. Each `validator` returns the error text, or `null` when the value is fine.

**Key code (Name and Amount)**

```dart
TextFormField(
  decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
  onChanged: (value) => setState(() => _name = value.trim()),
  validator: (value) {
    if (value == null || value.trim().isEmpty) return 'Name cannot be empty.';
    if (value.trim().length > 50) return 'Name must be at most 50 characters.';
    return null;
  },
),
TextFormField(
  decoration: const InputDecoration(labelText: 'Amount', border: OutlineInputBorder()),
  keyboardType: TextInputType.number,
  onChanged: (value) => setState(() => _amount = int.tryParse(value) ?? 0),
  validator: (value) {
    final amount = int.tryParse(value ?? '');
    if (amount == null) return 'Enter a whole number.';
    if (amount < 1) return 'Amount must be at least 1.';
    return null;
  },
),
```

**Dropdown and checkbox**

```dart
DropdownButtonFormField<String>(
  initialValue: _category,
  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
  onChanged: (value) => setState(() => _category = value!),
),
CheckboxListTile(
  title: const Text('Grown indoors'),
  value: _isIndoor,
  onChanged: (value) => setState(() => _isIndoor = value ?? false),
),
```

Notes is the same as Name but with `maxLines: 3` and only the "at most 200" check (empty is allowed).

**Why**
- `.trim()` removes spaces, so "   " counts as empty. The soal says "not only spaces".
- `int.tryParse("abc")` gives `null` instead of crashing, so one check covers letters and decimals like "2.5".
- In Flutter 3.47 the dropdown uses `initialValue` (the old name was `value`). It must be one of the `items`, or you get "There should be exactly one item with value".
- A `CheckboxListTile` is not a form field, so it has no validator. Its value is just a `bool` in the state.

**Usual mistakes**
- Forgetting `key: _formKey` on the `Form`: `_formKey.currentState!` crashes with "Null check operator used on a null value".
- Error texts not exactly the same as the soal (the self-check tests look for them).
- `Column` without `SingleChildScrollView`: yellow-black overflow when the keyboard opens.

**Check:** `flutter test`. Press Save with everything empty: "Name cannot be empty." and "Enter a whole number." show.

## TODO 4: Save and the dialog (15)

**Steps**
1. In `_save`, stop if `!_formKey.currentState!.validate()`.
2. Call `showDialog` with an `AlertDialog` titled "Plant saved!", one `Text` per value.
3. The OK button: `Navigator.pop(context)` using the dialog's own `context`, then `reset()` the form and put the dropdown and checkbox back with `setState`.

**Key code**

```dart
void _save() {
  if (!_formKey.currentState!.validate()) return;

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Plant saved!'),
      content: Column(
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
```

**Why**
- `validate()` runs every `validator` and shows the red texts. It returns `true` only if all of them returned `null`.
- The `builder` gives the dialog its own `context`. `Navigator.pop` with that context closes only the dialog, not the page.
- `mainAxisSize: MainAxisSize.min` stops the dialog from being as tall as the screen.
- `reset()` clears the text fields, but the dropdown and checkbox live in your own variables, so set them back yourself.

**Usual mistakes**
- Two `pop`s, so the page closes too.
- "Indoor: true" instead of "Indoor: Yes". Use the `? :` operator.

**Check:** fill the form, Save, the dialog lists every value, OK closes it and the form is empty again.

## TODO 5: drawer (10)

**Steps**
1. In `left_drawer.dart`, the `Drawer` has a `ListView` with a `DrawerHeader` and three `ListTile`s.
2. Each `onTap` calls `Navigator.pushReplacement` with a `MaterialPageRoute` to its page.
3. Add `drawer: const LeftDrawer()` to the `Scaffold` of all three pages.

**Key code**

```dart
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
// same for 'Add Plant' -> AddPlantPage and 'My Plants' -> PlantListPage
```

**Why:** `pushReplacement` swaps the current page for the new one, so moving around with the drawer does not build up a tall stack of pages. This is exactly Tutorial 09's drawer.

**Usual mistakes**
- Forgetting the drawer on one page (the soal says all three).
- Missing imports. Use `Ctrl+.` on the red class name to add them.

**Check:** open the drawer on each page and go everywhere.

## TODO 6: cards open pages (5)

**Key code (inside `onTap`, after the SnackBar)**

```dart
if (item.name == 'Add Plant') {
  Navigator.push(context, MaterialPageRoute(builder: (context) => const AddPlantPage()));
} else if (item.name == 'My Plants') {
  Navigator.push(context, MaterialPageRoute(builder: (context) => const PlantListPage()));
}
```

**Why:** `push` puts the new page on top, so the Back arrow returns home. This is the push vs pushReplacement question from Tutorial 09: push keeps the old page under it, pushReplacement throws the old page away.

**Check:** tap Add Plant, a Back arrow appears in the app bar, it returns home. Logout only shows the SnackBar.

## TODO 7: `Plant.fromJson` (8)

**Key code**

```dart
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
```

**Why**
- The JSON keys are snake_case (`is_indoor`, `planted_on`) because that is what Django sends. Dart fields are camelCase. Copy the keys exactly from the API in the browser.
- Dates come as text ("2026-11-02"), so `DateTime.parse` turns them into a `DateTime`.
- `as String?` allows `null`. `notes` is `null` for some plants, and `as String` would crash with "type 'Null' is not a subtype of type 'String'".
- `factory` is a constructor that can run code before returning the object.

## TODO 8: `fetchPlants` (7)

**Key code**

```dart
static Future<List<Plant>> fetchPlants() async {
  final response = await http.get(Uri.parse('$baseUrl/api/v1/plants/'));
  if (response.statusCode != 200) {
    throw Exception('Failed to load plants (${response.statusCode})');
  }
  final List<dynamic> data = jsonDecode(response.body);
  return data.map((item) => Plant.fromJson(item as Map<String, dynamic>)).toList();
}
```

**Why:** `await` waits for the answer without freezing the app. `jsonDecode` turns the text into a Dart `List` of `Map`s. `.map(...).toList()` turns every map into a `Plant`. Throwing an `Exception` sends the `FutureBuilder` into its error state.

**Usual mistakes**
- Missing trailing `/` in the URL (Django gives 404 or a redirect).
- Chrome shows "XMLHttpRequest error": the server is not running or CORS is not set. See the [debug list](../04-debug-list.md).

## TODO 9: list page (15)

**Steps**
1. `late Future<List<Plant>> _future;` and set it in `initState`.
2. `_reload()` sets a new Future inside `setState`.
3. `FutureBuilder` with four states: waiting, error, empty, data.

**Key code**

```dart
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

// body:
FutureBuilder<List<Plant>>(
  future: _future,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${snapshot.error}'),
            ElevatedButton(onPressed: _reload, child: const Text('Retry')),
          ],
        ),
      );
    }
    final plants = snapshot.data ?? [];
    if (plants.isEmpty) return const Center(child: Text('No plants yet.'));
    return ListView.builder(
      itemCount: plants.length,
      itemBuilder: (context, index) {
        final plant = plants[index];
        return Card(
          child: ListTile(
            title: Text(plant.name),
            subtitle: Text('${plant.category} · planted ${plant.plantedOn.toIso8601String().substring(0, 10)}'),
            trailing: Text('x${plant.amount}'),
          ),
        );
      },
    );
  },
),
```

**Why**
- `build` can run many times (every `setState`, every keyboard open). A Future made in `build` sends a new request each time. `initState` runs once.
- Retry makes a **new** Future. The same Future would just give the same error again.
- `toIso8601String()` gives "2026-11-02T00:00:00.000", and `substring(0, 10)` keeps "2026-11-02".
- `ListView.builder` only builds the rows that are on screen.

**Check:** with the server on you see 5 cards. Stop the server (`Ctrl+C`), press Retry: the error and the Retry button show. Start it again, Retry, the list is back.

## TODO 10: clean up (5)

```bash
flutter analyze
```

Fix everything it lists, then search for `TODO` (`Ctrl+Shift+F`) and delete the comments. You want "No issues found!".

---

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
