---
title: "Mock 2 solution"
parent: Solutions
nav_order: 2
---

{% raw %}
# Mock 2 solution: Workshop Hub

Try [Mock 2](../mock2/SOAL.md) first. This page goes through every part: where it comes from in the tutorials, the steps, the key code, why it works, the usual mistakes and how to check it. The full code of every file is at the bottom.

[Download all solutions (zip)](../downloads/solutions.zip){: .btn .btn-primary } [Back to the soal](../mock2/SOAL.md){: .btn }

Checked on Flutter 3.47.9: `flutter analyze` says "No issues found!" and `flutter test` passes 5 tests. `tool/e2e.dart` was also run against the live backend: list (4 workshops), Seeds filter (1), wrong password (400), create (201, host "student"), delete someone else's workshop (403), delete your own (204), bad create (400 with the date and capacity errors).

## Where each part comes from

| Part | Points | Topic | Where to look it up |
|---|---|---|---|
| A1, A2 | 10 | `fromJson` / `toJson` by hand | Tutorial 10: Step 2.3 "Align the Project Model with Tutorial 07's API Schema". Tutorial 07: the serializer decides the JSON field names |
| B1 to B4 | 15 | http GET / POST / DELETE, `ApiException` | Tutorial 10: Step 3.1 "Create lib/services/api_client.dart" (the same `ApiException` idea). Assignment 9 (your experience POST) |
| C1, C2 | 6 | `AuthState` + provider | Tutorial 10: Step 4.1 "Manage Session State with AuthState (ChangeNotifier)" and Step 4.2 "Inject Dependencies with MultiProvider" |
| C3, C4 | 9 | Login page, `ensureLoggedIn` | Tutorial 10: Step 4.3 "Build LoginScreen and ensureLoggedIn Guard" |
| D1 to D3 | 20 | Dropdown filter, `FutureBuilder`, `RefreshIndicator` | Tutorial 10: Step 3.2 "Fetch Projects in ProjectListScreen" (FutureBuilder + RefreshIndicator). Tutorial 09: "Layouts" (Column, Expanded, ListView) |
| E1 to E3 | 10 | Detail page, return a value, AlertDialog | Tutorial 09: "Navigation" (push / pop) and "Displaying data" (AlertDialog). Assignment 9 (experience detail) |
| F1 to F3 | 25 | Form, date picker, switch, POST with token | Tutorial 09: "Form and input widgets". Tutorial 10: Step 4.4 "Guard Protected Actions" (validate, ensureLoggedIn, 401 means log out) |
| G1 | 3 | Drawer that changes with login | Tutorial 09: "Drawer". Tutorial 10: Step 4.4 (Login / Logout tiles with `context.watch<AuthState>()`) |
| G | 2 | Clean up | Tutorial 08: "Code Quality Check with flutter analyze" |

Backend side (you only run it, but the rules come from here): Tutorial 07, `@api_view`, serializer `validate_<field>`, `permission_classes`, and Tutorial 10 Step 1.1 and 1.2 (authtoken, CORS, token login).

Good order in the quiz: A, B (they are short and everything uses them), then D, then C, then F, then E and G. If time is short, F gives the most points.

---

## Part A: model (10)

### A1. `fromJson` (6)

```dart
factory Workshop.fromJson(Map<String, dynamic> json) {
  return Workshop(
    id: json['id'] as int,
    title: json['title'] as String,
    category: json['category'] as String,
    price: double.parse(json['price'] as String), // "25000.00" -> 25000.0
    date: DateTime.parse(json['date'] as String),
    capacity: json['capacity'] as int,
    isOnline: json['is_online'] as bool,
    description: json['description'] as String? ?? '',
    host: json['host'] as String? ?? '',
  );
}
```

**Why**
- Django's `DecimalField` is sent as a **string** so no cents get lost. `json['price'] as double` crashes with "type 'String' is not a subtype of type 'double'". `double.parse` fixes it.
- `as String? ?? ''` means: allow `null` (or a missing key), and use `''` then.
- Keys are snake_case as Django sends them (`is_online`).

### A2. `toJson` (4)

```dart
Map<String, dynamic> toJson() => {
  'title': title,
  'category': category,
  'price': price.toStringAsFixed(2),            // 5000.5 -> "5000.50"
  'date': date.toIso8601String().substring(0, 10), // "2027-01-09"
  'capacity': capacity,
  'is_online': isOnline,
  'description': description,
};
```

**Why:** `id` and `host` are set by the server (`host` is `request.user`), so you do not send them. Django's `DateField` wants "YYYY-MM-DD", not the full time.

**Check:** `flutter test` (the self-check tests both).

## Part B: API service (15)

The helper `_check` is already the pattern: it throws for every status that is not 2xx.

```dart
static void _check(http.Response response) {
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw ApiException(response.statusCode, response.body);
  }
}
```

### B1. `fetchWorkshops` (4)

```dart
static Future<List<Workshop>> fetchWorkshops({String? category}) async {
  var url = '$baseUrl/api/v1/workshops/';
  if (category != null) {
    url += '?category=${Uri.encodeQueryComponent(category)}';
  }
  final response = await http.get(Uri.parse(url));
  _check(response);
  final List<dynamic> data = jsonDecode(response.body);
  return data.map((item) => Workshop.fromJson(item as Map<String, dynamic>)).toList();
}
```

`{String? category}` is a named, optional parameter. `null` means "all". `encodeQueryComponent` makes spaces and symbols safe in a URL.

### B2. `login` (3)

```dart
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
```

### B3. `createWorkshop` (5)

```dart
static Future<Workshop> createWorkshop(Workshop workshop, String token) async {
  final response = await http.post(
    Uri.parse('$baseUrl/api/v1/workshops/'),
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Token $token',
    },
    body: jsonEncode(workshop.toJson()),
  );
  _check(response);
  return Workshop.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
}
```

### B4. `deleteWorkshop` (3)

```dart
static Future<void> deleteWorkshop(int id, String token) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/api/v1/workshops/$id/'),
    headers: {'Authorization': 'Token $token'},
  );
  _check(response);
}
```

**Why**
- `jsonEncode` turns a Dart map into JSON text. Without the `Content-Type: application/json` header, DRF does not read the body as JSON and answers 400 "This field is required." for every field.
- The header is `Token <key>` with a **space** after `Token`. DRF's `TokenAuthentication` reads exactly that. "Bearer" or no space gives 401.
- DELETE answers 204 with an empty body, so do not `jsonDecode` it.
- The headers are plain strings, not `dart:io` `HttpHeaders`, because `dart:io` breaks Chrome builds (Tutorial 10 Step 3.1 says the same).

**Usual mistakes:** forgetting `_check` (a 400 then crashes inside `fromJson` with a confusing error), forgetting the trailing `/` before `?category=`.

## Part C: login with provider (15)

### C1. `AuthState` (4)

```dart
class AuthState extends ChangeNotifier {
  String? _token;
  String? _username;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await ApiService.login(username, password);
    _username = username;
    notifyListeners();
  }

  void logout() {
    _token = null;
    _username = null;
    notifyListeners();
  }
}
```

`notifyListeners()` is what tells every `context.watch<AuthState>()` widget to rebuild. Forget it and the drawer still says "Not logged in" after you log in. If `ApiService.login` throws, the lines after it never run, so a wrong password stores nothing.

### C2. provider in `main()` (2)

```dart
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthState(),
      child: const WorkshopHubApp(),
    ),
  );
}
```

It sits **above** `MaterialApp`, so every page can reach it. Tutorial 10 uses `MultiProvider` because it has two objects. With one, `ChangeNotifierProvider` alone is enough.

`context.watch<AuthState>()` inside `build`: rebuild when it changes. `context.read<AuthState>()` inside `onPressed` or an async method: just use it once. Using `watch` outside `build` throws an error.

### C3. login form (6)

```dart
Future<void> _submit() async {
  if (!_formKey.currentState!.validate()) return;
  setState(() => _isSubmitting = true);
  try {
    await context.read<AuthState>().login(_username, _password);
    if (!mounted) return;
    Navigator.pop(context, true);
  } on ApiException catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Login failed (${e.statusCode}).')),
    );
  } catch (_) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not reach the server.')),
    );
  } finally {
    if (mounted) setState(() => _isSubmitting = false);
  }
}
```

**Why**
- `on ApiException catch (e)` catches only our error (the server answered, but with 400). `catch (_)` catches the rest, like a stopped server.
- `if (!mounted) return;` after every `await`: the user may have left the page while waiting, and using `context` then gives "setState() called after dispose()".
- `Navigator.pop(context, true)` closes the page **and sends back** `true`.
- The password field has `obscureText: true`.

### C4. `ensureLoggedIn` (3)

```dart
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) return true;
  final loggedIn = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => const LoginPage()),
  );
  return loggedIn ?? false;
}
```

`await Navigator.push` waits until the pushed page pops, and gives you the value it popped with. If the user presses Back, the value is `null`, so `?? false`.

**Check:** log in with `student` / `pbp-quiz3`. Wrong password: "Login failed (400).". Stop the server: "Could not reach the server.".

## Part D: workshop list (20)

### D1. `formatPrice` (2)

```dart
String formatPrice(double price) =>
    price == 0 ? 'Free' : 'Rp ${price.toStringAsFixed(0)}';
```

### D2, D3. the page (18)

```dart
String? _category; // null means all
late Future<List<Workshop>> _future;

@override
void initState() {
  super.initState();
  _future = ApiService.fetchWorkshops(category: _category);
}

Future<void> _reload() async {
  final future = ApiService.fetchWorkshops(category: _category);
  setState(() => _future = future);
  await future;
}
```

The body:

```dart
Column(
  children: [
    Padding(
      padding: const EdgeInsets.all(16),
      child: DropdownButtonFormField<String?>(
        initialValue: _category,
        decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
        items: [
          const DropdownMenuItem<String?>(value: null, child: Text('All')),
          ...workshopCategories.map((c) => DropdownMenuItem<String?>(value: c, child: Text(c))),
        ],
        onChanged: (value) {
          _category = value;
          _reload();
        },
      ),
    ),
    Expanded(
      child: FutureBuilder<List<Workshop>>(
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
                  Text('Could not load workshops.\n${snapshot.error}'),
                  ElevatedButton(onPressed: _reload, child: const Text('Retry')),
                ],
              ),
            );
          }
          final workshops = snapshot.data ?? [];
          if (workshops.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [SizedBox(height: 120), Center(child: Text('No workshops found.'))],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              itemCount: workshops.length,
              itemBuilder: (context, index) {
                final w = workshops[index];
                return Card(
                  child: ListTile(
                    title: Text(w.title),
                    subtitle: Text('${w.category} · ${formatDate(w.date)}'),
                    trailing: Text(formatPrice(w.price)),
                    onTap: () => _openDetail(w),
                  ),
                );
              },
            ),
          );
        },
      ),
    ),
  ],
),
```

**Why**
- The dropdown type is `String?` so "All" can be `null`, and `fetchWorkshops(category: null)` loads everything.
- `Expanded` gives the `FutureBuilder` the space left under the dropdown. A `ListView` straight inside a `Column` gives "Vertical viewport was given unbounded height".
- `RefreshIndicator.onRefresh` needs a function that returns a `Future`. The spinner stays until that Future ends, which is why `_reload` is `async` and does `await future`.
- The empty state is also a `ListView` with `AlwaysScrollableScrollPhysics`, because pull-to-refresh only works on something that scrolls.

**Check:** pick Seeds, 1 workshop. Pick All, 4 again. Pull down, the spinner shows.

## Part E: detail and delete (10)

### E1. open the detail and reload after (3)

```dart
Future<void> _openDetail(Workshop workshop) async {
  final changed = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => WorkshopDetailPage(workshop: workshop)),
  );
  if (changed == true) _reload();
}
```

The workshop goes to the new page through its constructor (`final Workshop workshop;`). The detail page pops with `true` after a delete, so the list reloads only then.

### E2. show Delete only to the host (2)

```dart
final auth = context.watch<AuthState>();
final isHost = auth.isLoggedIn && auth.username == workshop.host;
...
if (isHost)
  ElevatedButton.icon(
    onPressed: () => _delete(context),
    icon: const Icon(Icons.delete),
    label: const Text('Delete'),
  ),
```

`watch` makes the button appear right after you log in, without leaving the page. `if (...)` inside a `children` list is a Dart "collection if".

### E3. confirm and delete (5)

```dart
Future<void> _delete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete this workshop?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  try {
    await ApiService.deleteWorkshop(workshop.id!, context.read<AuthState>().token!);
    messenger.showSnackBar(const SnackBar(content: Text('Workshop deleted.')));
    if (context.mounted) Navigator.pop(context, true);
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Could not delete (${e.statusCode}).')));
  }
}
```

**Why**
- `showDialog<bool>` returns what the dialog popped with, the same trick as `ensureLoggedIn`. Tapping outside the dialog gives `null`, so check `ok != true`.
- The `ScaffoldMessenger` is saved **before** the `await`. After the page pops, its `context` is gone, but the saved messenger still shows the SnackBar on the list page.
- The detail page is a `StatelessWidget`, so it uses `context.mounted` instead of `mounted`.

**Check:** as `student`, delete "Harvest Day at the Faculty Garden": SnackBar, back on the list, 3 left. For the 403, change `isHost` to `auth.isLoggedIn` for a moment and delete one by `gardener`: "Could not delete (403).". Then change it back.

## Part F: Add Workshop form (25)

### F1. the inputs (12)

Same pattern as Mock 1 for Title and Description. The new parts:

```dart
TextFormField(
  decoration: const InputDecoration(labelText: 'Price (Rp)', border: OutlineInputBorder()),
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  onChanged: (value) => _price = double.tryParse(value) ?? 0,
  validator: (value) {
    final price = double.tryParse(value ?? '');
    if (price == null || price < 0) return 'Enter a valid price.';
    return null;
  },
),
TextFormField(
  decoration: const InputDecoration(labelText: 'Capacity', border: OutlineInputBorder()),
  keyboardType: TextInputType.number,
  onChanged: (value) => _capacity = int.tryParse(value) ?? 0,
  validator: (value) {
    final capacity = int.tryParse(value ?? '');
    if (capacity == null || capacity < 1 || capacity > 100) {
      return 'Capacity must be between 1 and 100.';
    }
    return null;
  },
),
Row(
  children: [
    Expanded(
      child: Text(_date == null ? 'No date chosen' : 'Date: ${formatDate(_date!)}'),
    ),
    TextButton.icon(
      onPressed: _pickDate,
      icon: const Icon(Icons.calendar_today),
      label: const Text('Pick date'),
    ),
  ],
),
SwitchListTile(
  title: const Text('Online workshop'),
  value: _isOnline,
  onChanged: (value) => setState(() => _isOnline = value),
),
```

`Expanded` around the text stops the `Row` from overflowing on a narrow screen. Things that change what you see (date, switch, dropdown) need `setState`. Text fields do not, because the field shows its own text.

### F2. date picker (3)

```dart
Future<void> _pickDate() async {
  final today = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: _date ?? today,
    firstDate: DateTime(today.year, today.month, today.day),
    lastDate: DateTime(today.year + 2),
  );
  if (picked != null) setState(() => _date = picked);
}
```

`showDatePicker` returns `null` when the user cancels, so only save a real date. `firstDate` is today at 00:00, so you cannot pick a past day (the server would reject it anyway).

### F3. `_save` (10)

```dart
Future<void> _save() async {
  if (!_formKey.currentState!.validate()) return;
  if (_date == null) {
    _showMessage('Please pick a date.');
    return;
  }

  final loggedIn = await ensureLoggedIn(context);
  if (!loggedIn || !mounted) return;

  setState(() => _isSubmitting = true);
  final workshop = Workshop(
    title: _title, category: _category, price: _price, date: _date!,
    capacity: _capacity, isOnline: _isOnline, description: _description,
  );

  try {
    await ApiService.createWorkshop(workshop, context.read<AuthState>().token!);
    if (!mounted) return;
    _showMessage('Workshop created!');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const WorkshopListPage()),
    );
  } on ApiException catch (e) {
    if (!mounted) return;
    if (e.statusCode == 401) {
      context.read<AuthState>().logout();
      _showMessage('Your login expired. Please log in again.');
    } else {
      _showMessage('Could not save: ${_serverErrors(e.body)}');
    }
  } catch (_) {
    if (mounted) _showMessage('Could not reach the server.');
  } finally {
    if (mounted) setState(() => _isSubmitting = false);
  }
}

String _serverErrors(String body) {
  try {
    final data = jsonDecode(body) as Map<String, dynamic>;
    return data.values.map((v) => v is List ? v.join(' ') : v.toString()).join(' ');
  } catch (_) {
    return body;
  }
}
```

And the button: `onPressed: _isSubmitting ? null : _save`. A `null` `onPressed` makes the button grey and not clickable.

**Why**
- The date is not a form field, so `validate()` does not check it. Check it yourself right after.
- The order matters: check the form first, then ask for login, so the user does not log in just to see "Title cannot be empty.".
- 401 means the token is wrong or gone, so log out and the user can log in again.
- A DRF 400 body looks like `{"date": ["Date cannot be in the past."], "capacity": ["..."]}`. `_serverErrors` joins all the messages into one line.
- `pushReplacement` to the list: the form is gone from the stack, so Back does not return to a filled form.

**Check:** `flutter test`. Save empty, the red texts show. Valid data and no date: "Please pick a date.". Log out and save: the login page opens first. After saving you are on the list and the new workshop is there.

## Part G: drawer and clean up (5)

### G1. drawer (3)

```dart
final auth = context.watch<AuthState>();
...
DrawerHeader(
  decoration: const BoxDecoration(color: Colors.teal),
  child: Text(auth.isLoggedIn ? 'Logged in as ${auth.username}' : 'Not logged in'),
),
ListTile(
  leading: const Icon(Icons.add),
  title: const Text('Add Workshop'),
  onTap: () => Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const AddWorkshopPage()),
  ),
),
if (auth.isLoggedIn)
  ListTile(
    leading: const Icon(Icons.logout),
    title: const Text('Logout'),
    onTap: () {
      auth.logout();
      Navigator.pop(context); // close the drawer
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logged out.')));
    },
  )
else
  ListTile(
    leading: const Icon(Icons.login),
    title: const Text('Login'),
    onTap: () {
      Navigator.pop(context); // close the drawer first
      Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginPage()));
    },
  ),
```

Closing the drawer with `Navigator.pop` before pushing the login page means Back from the login page does not show the open drawer again. The drawer is also a route on the stack.

### Clean up (2)

```bash
flutter analyze
flutter test
```

Fix every line `analyze` prints, delete the `// TODO` comments (`Ctrl+Shift+F`, search `TODO`), and check "No issues found!".

---

## Solution code

### `lib/main.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
import 'package:workshop_hub/services/auth_state.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthState(),
      child: const WorkshopHubApp(),
    ),
  );
}

class WorkshopHubApp extends StatelessWidget {
  const WorkshopHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workshop Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const WorkshopListPage(),
    );
  }
}
```

### `lib/models/workshop.dart`

```dart
class Workshop {
  final int? id; // null for a new workshop, the server gives the id
  final String title;
  final String category;
  final double price;
  final DateTime date;
  final int capacity;
  final bool isOnline;
  final String description;
  final String host; // username of the host, read only

  Workshop({
    this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.date,
    required this.capacity,
    required this.isOnline,
    this.description = '',
    this.host = '',
  });

  factory Workshop.fromJson(Map<String, dynamic> json) {
    return Workshop(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      // Django sends DecimalField values as strings, like "25000.00".
      price: double.parse(json['price'] as String),
      date: DateTime.parse(json['date'] as String),
      capacity: json['capacity'] as int,
      isOnline: json['is_online'] as bool,
      description: json['description'] as String? ?? '',
      host: json['host'] as String? ?? '',
    );
  }

  /// Body for POST. id and host are set by the server, so they are left out.
  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'price': price.toStringAsFixed(2),
        'date': date.toIso8601String().substring(0, 10),
        'capacity': capacity,
        'is_online': isOnline,
        'description': description,
      };
}
```

### `lib/screens/add_workshop_page.dart`

```dart
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/login_page.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
import 'package:workshop_hub/services/api_service.dart';
import 'package:workshop_hub/services/auth_state.dart';
import 'package:workshop_hub/widgets/left_drawer.dart';

class AddWorkshopPage extends StatefulWidget {
  const AddWorkshopPage({super.key});

  @override
  State<AddWorkshopPage> createState() => _AddWorkshopPageState();
}

class _AddWorkshopPageState extends State<AddWorkshopPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _category = workshopCategories.first;
  double _price = 0;
  int _capacity = 0;
  DateTime? _date;
  bool _isOnline = false;
  String _description = '';
  bool _isSubmitting = false;

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Turns {"capacity": ["Capacity must be ..."]} into one readable line.
  String _serverErrors(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      return data.values
          .map((v) => v is List ? v.join(' ') : v.toString())
          .join(' ');
    } catch (_) {
      return body;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      _showMessage('Please pick a date.');
      return;
    }

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    setState(() => _isSubmitting = true);
    final workshop = Workshop(
      title: _title,
      category: _category,
      price: _price,
      date: _date!,
      capacity: _capacity,
      isOnline: _isOnline,
      description: _description,
    );

    try {
      await ApiService.createWorkshop(
        workshop,
        context.read<AuthState>().token!,
      );
      if (!mounted) return;
      _showMessage('Workshop created!');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const WorkshopListPage()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        context.read<AuthState>().logout();
        _showMessage('Your login expired. Please log in again.');
      } else {
        _showMessage('Could not save: ${_serverErrors(e.body)}');
      }
    } catch (_) {
      if (mounted) _showMessage('Could not reach the server.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Workshop'),
        backgroundColor: Colors.teal,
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
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _title = value.trim(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title cannot be empty.';
                  }
                  if (value.trim().length > 80) {
                    return 'Title must be at most 80 characters.';
                  }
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
                items: workshopCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Price (Rp)',
                  hintText: '0 for a free workshop',
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) => _price = double.tryParse(value) ?? 0,
                validator: (value) {
                  final price = double.tryParse(value ?? '');
                  if (price == null || price < 0) {
                    return 'Enter a valid price.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => _capacity = int.tryParse(value) ?? 0,
                validator: (value) {
                  final capacity = int.tryParse(value ?? '');
                  if (capacity == null || capacity < 1 || capacity > 100) {
                    return 'Capacity must be between 1 and 100.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _date == null
                          ? 'No date chosen'
                          : 'Date: ${formatDate(_date!)}',
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Pick date'),
                  ),
                ],
              ),
              SwitchListTile(
                title: const Text('Online workshop'),
                value: _isOnline,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) => setState(() => _isOnline = value),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onChanged: (value) => _description = value.trim(),
                validator: (value) => (value != null && value.length > 200)
                    ? 'Description must be at most 200 characters.'
                    : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                onPressed: _isSubmitting ? null : _save,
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

### `lib/screens/login_page.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/services/api_service.dart';
import 'package:workshop_hub/services/auth_state.dart';

/// Returns true when the user is logged in, opening [LoginPage] if needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) return true;
  final loggedIn = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => const LoginPage()),
  );
  return loggedIn ?? false;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _password = '';
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      await context.read<AuthState>().login(_username, _password);
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed (${e.statusCode}).')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not reach the server.')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => _username = value.trim(),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Username cannot be empty.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                onChanged: (value) => _password = value,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Password cannot be empty.'
                    : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### `lib/screens/workshop_detail_page.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
import 'package:workshop_hub/services/api_service.dart';
import 'package:workshop_hub/services/auth_state.dart';

class WorkshopDetailPage extends StatelessWidget {
  const WorkshopDetailPage({super.key, required this.workshop});

  final Workshop workshop;

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this workshop?'),
        content: Text('"${workshop.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiService.deleteWorkshop(
        workshop.id!,
        context.read<AuthState>().token!,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Workshop deleted.')),
      );
      if (context.mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not delete (${e.statusCode}).')),
      );
    }
  }

  Widget _row(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final isHost = auth.isLoggedIn && auth.username == workshop.host;

    return Scaffold(
      appBar: AppBar(
        title: Text(workshop.title),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Card(
            child: Column(
              children: [
                _row(Icons.category, 'Category', workshop.category),
                _row(Icons.calendar_today, 'Date', formatDate(workshop.date)),
                _row(Icons.payments, 'Price', formatPrice(workshop.price)),
                _row(Icons.people, 'Capacity', '${workshop.capacity} people'),
                _row(
                  workshop.isOnline ? Icons.videocam : Icons.place,
                  'Where',
                  workshop.isOnline ? 'Online' : 'In person',
                ),
                _row(Icons.person, 'Host', workshop.host),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              workshop.description.isEmpty
                  ? 'No description.'
                  : workshop.description,
            ),
          ),
          if (isHost)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete),
                label: const Text('Delete'),
              ),
            ),
        ],
      ),
    );
  }
}
```

### `lib/screens/workshop_list_page.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/workshop_detail_page.dart';
import 'package:workshop_hub/services/api_service.dart';
import 'package:workshop_hub/widgets/left_drawer.dart';

const List<String> workshopCategories = [
  'Planting',
  'Composting',
  'Harvesting',
  'Seeds',
];

String formatDate(DateTime d) => d.toIso8601String().substring(0, 10);

String formatPrice(double price) =>
    price == 0 ? 'Free' : 'Rp ${price.toStringAsFixed(0)}';

class WorkshopListPage extends StatefulWidget {
  const WorkshopListPage({super.key});

  @override
  State<WorkshopListPage> createState() => _WorkshopListPageState();
}

class _WorkshopListPageState extends State<WorkshopListPage> {
  String? _category; // null means all categories
  late Future<List<Workshop>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchWorkshops(category: _category);
  }

  Future<void> _reload() async {
    final future = ApiService.fetchWorkshops(category: _category);
    setState(() => _future = future);
    await future;
  }

  Future<void> _openDetail(Workshop workshop) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => WorkshopDetailPage(workshop: workshop),
      ),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workshops'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DropdownButtonFormField<String?>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('All')),
                ...workshopCategories.map(
                  (c) => DropdownMenuItem<String?>(value: c, child: Text(c)),
                ),
              ],
              onChanged: (value) {
                _category = value;
                _reload();
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Workshop>>(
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
                            'Could not load workshops.\n${snapshot.error}',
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
                final workshops = snapshot.data ?? [];
                if (workshops.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No workshops found.')),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: workshops.length,
                    itemBuilder: (context, index) {
                      final w = workshops[index];
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            w.isOnline ? Icons.videocam : Icons.place,
                            color: Colors.teal,
                          ),
                          title: Text(w.title),
                          subtitle: Text('${w.category} · ${formatDate(w.date)}'),
                          trailing: Text(formatPrice(w.price)),
                          onTap: () => _openDetail(w),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

### `lib/services/api_service.dart`

```dart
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
```

### `lib/services/auth_state.dart`

```dart
import 'package:flutter/foundation.dart';
import 'package:workshop_hub/services/api_service.dart';

/// Keeps the login token in memory and tells listening widgets when it changes.
class AuthState extends ChangeNotifier {
  String? _token;
  String? _username;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await ApiService.login(username, password);
    _username = username;
    notifyListeners();
  }

  void logout() {
    _token = null;
    _username = null;
    notifyListeners();
  }
}
```

### `lib/widgets/left_drawer.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:workshop_hub/screens/add_workshop_page.dart';
import 'package:workshop_hub/screens/login_page.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
import 'package:workshop_hub/services/auth_state.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.teal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Workshop Hub',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  auth.isLoggedIn
                      ? 'Logged in as ${auth.username}'
                      : 'Not logged in',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Workshops'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const WorkshopListPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Workshop'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AddWorkshopPage()),
              );
            },
          ),
          if (auth.isLoggedIn)
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                auth.logout();
                Navigator.pop(context); // close the drawer
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out.')),
                );
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login'),
              onTap: () {
                Navigator.pop(context); // close the drawer first
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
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
name: workshop_hub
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
  provider: ^6.1.5+1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true
```

### `test/check_test.dart`

```dart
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
```

{% endraw %}
