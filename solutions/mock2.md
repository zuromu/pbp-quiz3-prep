---
title: "Mock 2 solution"
parent: Solutions
nav_order: 2
---

{% raw %}
# Mock 2 solution: Workshop Hub

Try [Mock 2](../mock2/SOAL.md) first. This page explains each part, then shows all the code.

[Download all solutions (zip)](../downloads/solutions.zip){: .btn .btn-primary }

Checked on Flutter 3.47.9: `flutter analyze` says "No issues found!" and `flutter test` passes 5 tests. `tool/e2e.dart` was also run against the live backend. It got the list (4 workshops), the Seeds filter (1), a wrong-password login (400), a create (201, host "student"), a delete of someone else's workshop (403), a delete of its own (204), and a bad create (400 with the date and capacity errors).

## How each part works

**A: model.** Django sends `DecimalField` as a string, so `price: double.parse(json['price'] as String)`. Forgetting this gives `type 'String' is not a subtype of type 'double'`. `toJson` leaves out `id` and `host` because the server sets them, and sends the date as `toIso8601String().substring(0, 10)`.

**B: service.** All four methods call `_check`, which throws `ApiException(statusCode, body)` for anything that is not 2xx. Pages can then show the status code. The category goes in the query string with `Uri.encodeQueryComponent`. POST and DELETE send `'Authorization': 'Token $token'`, with a space after `Token`.

**C: login.** `AuthState extends ChangeNotifier`. `notifyListeners()` is what makes `context.watch<AuthState>()` widgets (the drawer, the detail page) rebuild. `ChangeNotifierProvider` in `main()` puts it above `MaterialApp`, so every page can reach it. `LoginPage` pops with `true`, and `ensureLoggedIn` awaits the push to get that value back. That is the "return data from a screen" pattern.

**D: list.** The dropdown uses `String?` items, where `null` means "All". Changing it sets the category and calls `_reload`, which makes a new Future inside `setState`. The `FutureBuilder` is inside `Expanded`, because a `ListView` inside a `Column` needs a bounded height. The empty state is also a scrollable `ListView`, so pull-to-refresh still works there.

**E: detail and delete.** The workshop is passed through the constructor. The detail page pops with `true` after a delete, and the list reloads when it gets `true` back. The ScaffoldMessenger is saved before the `await`, so the SnackBar still shows after the page closes. `context.mounted` is checked after every `await`.

**F: form.** `double.tryParse` and `int.tryParse` return `null` for bad input, so one check covers "not a number" and "out of range". The date is not a form field, so `_save` checks it by hand after `validate()`. When the server answers 400, the JSON body looks like `{"date": ["Date cannot be in the past."]}`. `_serverErrors` joins the messages into one line. `_isSubmitting` disables Save so a double tap does not create two workshops.

**G: drawer.** `context.watch<AuthState>()` picks "Login" or "Logout" and the header text. Close the drawer with `Navigator.pop(context)` before pushing the login page, so Back does not reopen the drawer.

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
