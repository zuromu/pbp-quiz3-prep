---
title: Cheat-sheet
nav_order: 4
---

# Cheat-sheet to memorize


Every snippet here is used in the mock solutions, which pass `flutter analyze` on Flutter 3.47.9.

**Imports.** Use whatever the template uses. Your own repo uses `import 'package:material_ui/material_ui.dart';`. Older templates use `import 'package:flutter/material.dart';`. Both give the same widgets. Do not mix both in one project.

---

## 1. Run the DRF backend fast

```bash
cd backend
python -m venv env
```

Activate it:

| OS | Command |
|---|---|
| Windows (CMD) | `env\Scripts\activate` |
| Windows (PowerShell) | `env\Scripts\Activate.ps1` |
| macOS / Linux | `source env/bin/activate` |

Then:

```bash
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

Optional:

```bash
python manage.py createsuperuser
python manage.py loaddata <fixture-name>
python manage.py test
```

- Check it works: open `http://127.0.0.1:8000/api/...` in the browser. DRF shows a page with the JSON.
- `python3` instead of `python` on a Mac.
- Port busy: `python manage.py runserver 8001` (then change the base URL in Flutter too).
- Leave this terminal running. Open a second terminal for Flutter.

## 2. Run Flutter

```bash
flutter pub get
flutter run -d chrome
```

- If Chrome mode crashes: `flutter run -d web-server --web-port 8080`, then open `http://localhost:8080`.
- In the terminal: `r` = hot reload, `R` = hot restart, `q` = quit.
- Before submitting: `flutter analyze` must say "No issues found!".

## 3. Form, TextFormField, validators

```dart
class AddPlantPage extends StatefulWidget {
  const AddPlantPage({super.key});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  int _amount = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Plant')),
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
                  hintText: 'Plant name',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _name = value),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name cannot be empty.';
                  }
                  if (value.trim().length > 50) {
                    return 'At most 50 characters.';
                  }
                  return null; // null means valid
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) =>
                    setState(() => _amount = int.tryParse(value) ?? 0),
                validator: (value) {
                  final n = int.tryParse(value ?? '');
                  if (n == null) return 'Enter a whole number.';
                  if (n <= 0) return 'Must be more than 0.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // all fields valid: show dialog / send data
                  }
                },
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

Remember:
- `validator` returns a **String** (the error message) when wrong, `null` when OK.
- `_formKey.currentState!.validate()` runs every validator and shows the red messages.
- `_formKey.currentState!.reset()` clears fields back to their `initialValue`.
- Use `SingleChildScrollView` around the Column, or the keyboard causes an overflow.
- Other useful validators:

```dart
// URL (optional field)
if (value != null && value.isNotEmpty && Uri.tryParse(value)?.hasAbsolutePath != true) {
  return 'Enter a valid URL.';
}
// email
if (!value.contains('@')) return 'Enter a valid email.';
// decimal
final d = double.tryParse(value ?? '');
```

## 4. Dropdown, checkbox, switch, date picker

State variables:

```dart
final List<String> _categories = ['Vegetable', 'Fruit', 'Herb'];
String _category = 'Vegetable';
bool _isIndoor = false;
DateTime? _plantedOn;
```

Dropdown:

```dart
DropdownButtonFormField<String>(
  initialValue: _category, // on older Flutter this is `value:`
  decoration: const InputDecoration(
    labelText: 'Category',
    border: OutlineInputBorder(),
  ),
  items: _categories
      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
      .toList(),
  onChanged: (value) => setState(() => _category = value!),
),
```

Checkbox and switch:

```dart
CheckboxListTile(
  title: const Text('Grown indoors'),
  value: _isIndoor,
  onChanged: (value) => setState(() => _isIndoor = value ?? false),
),
SwitchListTile(
  title: const Text('Grown indoors'),
  value: _isIndoor,
  onChanged: (value) => setState(() => _isIndoor = value),
),
```

Date picker (button + text):

```dart
Row(
  children: [
    Expanded(
      child: Text(_plantedOn == null
          ? 'No date chosen'
          : 'Planted: ${_plantedOn!.toString().substring(0, 10)}'),
    ),
    TextButton(
      onPressed: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _plantedOn ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (picked != null) setState(() => _plantedOn = picked);
      },
      child: const Text('Pick date'),
    ),
  ],
),
```

A date is not checked by `validate()`. Check it yourself in the Save button:

```dart
if (_formKey.currentState!.validate()) {
  if (_plantedOn == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please pick a date.')),
    );
    return;
  }
  // ...
}
```

Date to send to Django: `'${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'` gives `2026-12-02`. Shorter: `d.toIso8601String().substring(0, 10)`.

## 5. Navigator

```dart
// open a page on top (Back button returns here)
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const AddPlantPage()),
);

// close the top page (or a dialog)
Navigator.pop(context);

// close and send a value back
Navigator.pop(context, true);

// swap the current page (no way Back to it). Use for drawer items and after login.
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => const HomePage()),
);

// open and wait for a value back
final saved = await Navigator.push<bool>(
  context,
  MaterialPageRoute(builder: (context) => const AddPlantPage()),
);
if (saved == true) { /* reload */ }

// pass data to a page: through the constructor
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => PlantDetailPage(plant: plant)),
);
```

Explain in one line each:
- **push**: puts a new page on top of the stack. Back goes to the old page.
- **pop**: removes the top page. The page under it shows again.
- **pushReplacement**: replaces the top page with a new one, so Back does not return to it.

## 6. Drawer

`lib/widgets/left_drawer.dart`:

```dart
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
            child: Text(
              'Plant Tracker',
              style: TextStyle(color: Colors.white, fontSize: 24),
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
            leading: const Icon(Icons.add),
            title: const Text('Add Plant'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AddPlantPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
```

Use it: `Scaffold(appBar: ..., drawer: const LeftDrawer(), body: ...)`. The hamburger icon appears by itself.

## 7. Layout: Column, Row, Expanded, Padding, Card, GridView, ListView

```dart
Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Title', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(child: Card(child: Padding(padding: EdgeInsets.all(12), child: Text('A')))),
          Expanded(flex: 2, child: Card(child: Padding(padding: EdgeInsets.all(12), child: Text('B')))),
        ],
      ),
    ],
  ),
)
```

- `mainAxisAlignment` = along the direction (vertical for Column), `crossAxisAlignment` = across it.
- `Expanded` = take the leftover space. Fixes "RenderFlex overflowed" in a Row.
- Column does not scroll. Wrap with `SingleChildScrollView` or use `ListView`.

GridView of menu cards (Tutorial 8 style):

```dart
GridView.count(
  crossAxisCount: 3,
  shrinkWrap: true, // needed inside a Column
  primary: false,
  padding: const EdgeInsets.all(12),
  crossAxisSpacing: 10,
  mainAxisSpacing: 10,
  children: items.map((item) => ItemCard(item)).toList(),
)
```

Card with a tap (Tutorial 8 `ItemCard`):

```dart
Material(
  color: item.color,
  borderRadius: BorderRadius.circular(12),
  child: InkWell(
    onTap: () {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('You pressed the ${item.name} button!')));
    },
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: Colors.white, size: 30),
          Text(item.name, style: const TextStyle(color: Colors.white)),
        ],
      ),
    ),
  ),
)
```

ListView.builder:

```dart
ListView.builder(
  itemCount: plants.length,
  itemBuilder: (context, index) {
    final plant = plants[index];
    return Card(
      child: ListTile(
        leading: const Icon(Icons.eco),
        title: Text(plant.name),
        subtitle: Text(plant.category),
        trailing: Text('${plant.amount}'),
        onTap: () { /* push detail page */ },
      ),
    );
  },
)
```

## 8. Model with fromJson and toJson

JSON from Django:

```json
{"id": 1, "name": "Tomato", "category": "Vegetable", "amount": 3, "is_indoor": false, "planted_on": "2026-11-20", "notes": null}
```

Dart (write by hand, no internet needed):

```dart
class Plant {
  final int id;
  final String name;
  final String category;
  final int amount;
  final bool isIndoor;
  final DateTime plantedOn;
  final String? notes; // can be null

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

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'amount': amount,
        'is_indoor': isIndoor,
        'planted_on': plantedOn.toIso8601String().substring(0, 10),
        'notes': notes,
      };
}
```

Watch out:
- Django `DecimalField` comes as a **string** (`"12.50"`): use `double.parse(json['price'] as String)`.
- A number that can be `5` or `5.0`: `(json['x'] as num).toDouble()`.
- UUID id is a `String`, not an `int`.
- Key names must match the JSON exactly (`is_indoor`, not `isIndoor`).

## 9. http GET and POST

`pubspec.yaml` already has `http` in the template. If not: `flutter pub add http`.

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = 'http://localhost:8000'; // Chrome
// Android emulator: 'http://10.0.2.2:8000'

Future<List<Plant>> fetchPlants() async {
  final response = await http.get(
    Uri.parse('$baseUrl/api/v1/plants/'),
    headers: const {'Accept': 'application/json'},
  );
  if (response.statusCode != 200) {
    throw Exception('Failed to load plants (${response.statusCode})');
  }
  final List<dynamic> data = jsonDecode(response.body);
  return data.map((item) => Plant.fromJson(item as Map<String, dynamic>)).toList();
}

Future<Plant> createPlant(Plant plant, String token) async {
  final response = await http.post(
    Uri.parse('$baseUrl/api/v1/plants/'),
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      'Authorization': 'Token $token',
    },
    body: jsonEncode(plant.toJson()),
  );
  if (response.statusCode != 201) {
    throw Exception('Failed to save (${response.statusCode}): ${response.body}');
  }
  return Plant.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
}

Future<String> login(String username, String password) async {
  final response = await http.post(
    Uri.parse('$baseUrl/api/v1/auth/token/'),
    headers: const {'Content-Type': 'application/json'},
    body: jsonEncode({'username': username, 'password': password}),
  );
  if (response.statusCode != 200) {
    throw Exception('Login failed (${response.statusCode})');
  }
  return (jsonDecode(response.body) as Map<String, dynamic>)['token'] as String;
}

Future<void> deletePlant(int id, String token) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/api/v1/plants/$id/'),
    headers: {'Authorization': 'Token $token'},
  );
  if (response.statusCode != 204) {
    throw Exception('Failed to delete (${response.statusCode})');
  }
}
```

Status codes to know: 200 OK, 201 Created, 204 No Content (delete), 400 bad input, 401 not logged in, 403 not allowed, 404 not found, 405 wrong method, 500 server crash.

Do not forget the **trailing slash** at the end of Django URLs.

## 10. FutureBuilder with loading, error, empty

```dart
class _PlantListPageState extends State<PlantListPage> {
  late Future<List<Plant>> _future;

  @override
  void initState() {
    super.initState();
    _future = fetchPlants(); // in initState, NOT in build
  }

  void _reload() {
    setState(() {
      _future = fetchPlants();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plants')),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Plant>>(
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
                  Text('Error: ${snapshot.error}'),
                  ElevatedButton(onPressed: _reload, child: const Text('Retry')),
                ],
              ),
            );
          }
          final plants = snapshot.data ?? [];
          if (plants.isEmpty) {
            return const Center(child: Text('No plants yet.'));
          }
          return ListView.builder(
            itemCount: plants.length,
            itemBuilder: (context, index) => ListTile(title: Text(plants[index].name)),
          );
        },
      ),
    );
  }
}
```

Pull to refresh: wrap the ListView in `RefreshIndicator(onRefresh: () async => _reload(), child: ...)`.

## 11. Token login with provider (Tutorial 10 way)

`lib/auth_state.dart`:

```dart
class AuthState extends ChangeNotifier {
  String? _token;
  String? get token => _token;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await ApiService.login(username, password);
    notifyListeners();
  }

  void logout() {
    _token = null;
    notifyListeners();
  }
}
```

`main.dart`:

```dart
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthState(),
      child: const MyApp(),
    ),
  );
}
```

Use it:

```dart
final auth = context.read<AuthState>();   // in onPressed / initState
final auth = context.watch<AuthState>();  // in build, rebuilds on change
await auth.login(_username, _password);
ApiService.createPlant(plant, auth.token!);
```

After an `await`, before using `context` again: `if (!mounted) return;` (inside a State) or `if (!context.mounted) return;`.

## 12. SnackBar and AlertDialog

```dart
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Plant saved!')),
);
```

```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Plant saved'),
    content: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Name: $_name'),
          Text('Amount: $_amount'),
          Text('Category: $_category'),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () {
          Navigator.pop(context); // closes only the dialog
          _formKey.currentState!.reset();
        },
        child: const Text('OK'),
      ),
    ],
  ),
);
```

Confirm dialog that returns true / false:

```dart
final ok = await showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Delete this plant?'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
    ],
  ),
);
if (ok != true) return;
```

## 13. Dart basics that come up

- `String?` can be null. `!` says "I know it is not null". `??` gives a default: `name ?? 'Unknown'`.
- `late` = will be set before use (for example in `initState`).
- `final` = set once. `const` = known at compile time (use it on widgets that never change).
- `async` function returns a `Future`. `await` waits for it. Only use `await` inside `async`.
- `factory` constructor can return an object built from something else (like JSON).
- String interpolation: `'Hi $name'` and `'Total ${a + b}'`.
- `list.map((x) => ...).toList()`, `list.where((x) => x.isIndoor).toList()`.

## 14. Stateless vs Stateful (often asked)

- **StatelessWidget**: no data that changes. Example: menu page, drawer, a card.
- **StatefulWidget**: has a `State` with data that changes, and calls `setState` to redraw. Example: a form, a list that loads.
- `setState(() { ... })` tells Flutter to call `build` again.
- `BuildContext` = where a widget sits in the tree. Needed for `Navigator.of`, `ScaffoldMessenger.of`, `Theme.of`.

## 15. DRF side (only if they ask you to change the backend)

Serializer:

```python
from rest_framework import serializers
from .models import Plant

class PlantSerializer(serializers.ModelSerializer):
    class Meta:
        model = Plant
        fields = ["id", "name", "category", "amount", "is_indoor", "planted_on", "notes"]
        read_only_fields = ["id"]
```

Function view (course style):

```python
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticatedOrReadOnly
from rest_framework.response import Response
from rest_framework import status

@api_view(["GET", "POST"])
@permission_classes([IsAuthenticatedOrReadOnly])
def plant_list(request):
    if request.method == "GET":
        plants = Plant.objects.all()
        return Response(PlantSerializer(plants, many=True).data)
    serializer = PlantSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    serializer.save()
    return Response(serializer.data, status=status.HTTP_201_CREATED)
```

ViewSet + router (shorter, from the DRF docs):

```python
# views.py
from rest_framework import viewsets
class PlantViewSet(viewsets.ModelViewSet):
    queryset = Plant.objects.all()
    serializer_class = PlantSerializer

# urls.py
from rest_framework.routers import DefaultRouter
router = DefaultRouter()
router.register("plants", PlantViewSet)
urlpatterns = [path("api/v1/", include(router.urls))]
```

Settings to check for Flutter:

```python
ALLOWED_HOSTS = ["localhost", "127.0.0.1", "10.0.2.2"]
INSTALLED_APPS += ["rest_framework", "rest_framework.authtoken", "corsheaders"]
# "corsheaders.middleware.CorsMiddleware" goes ABOVE CommonMiddleware
CORS_ALLOW_ALL_ORIGINS = True
```

## Appendix: CookieRequest (older years only)

Older PBP years used `pbp_django_auth` with a `CookieRequest` in a `Provider`. This year's tutorials use `http` and a token instead. Only if the template uses it:

```dart
// main.dart
Provider(create: (_) => CookieRequest(), child: MaterialApp(...))

// in a widget
final request = context.watch<CookieRequest>();
final response = await request.login('$baseUrl/auth/login/', {'username': u, 'password': p});
if (request.loggedIn) { ... }
final data = await request.get('$baseUrl/json/');          // already decoded JSON
final res = await request.postJson('$baseUrl/create-flutter/', jsonEncode({...}));
```
