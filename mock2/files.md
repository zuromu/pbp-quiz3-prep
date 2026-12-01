---
title: "Mock 2: files"
parent: Mock quizzes
nav_order: 4
---

{% raw %}
## Flutter starter

### `lib/main.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';

void main() {
  // TODO C2: wrap the app in a ChangeNotifierProvider that creates AuthState,
  // so every page can use context.read<AuthState>() / context.watch<AuthState>().
  runApp(const WorkshopHubApp());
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

  // TODO A1: Build a Workshop from one JSON object of /api/v1/workshops/.
  // Open http://127.0.0.1:8000/api/v1/workshops/ and look at the types.
  // Careful: Django sends price as a STRING like "25000.00".
  factory Workshop.fromJson(Map<String, dynamic> json) {
    throw UnimplementedError('TODO A1');
  }

  // TODO A2: The JSON body for POST. Leave out id and host (the server sets
  // them). price as a string with 2 decimals, date as "YYYY-MM-DD".
  Map<String, dynamic> toJson() {
    throw UnimplementedError('TODO A2');
  }
}
```

### `lib/screens/add_workshop_page.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';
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

  // TODO F2: open showDatePicker (today up to 2 years ahead) and keep the
  // picked date in _date.
  Future<void> _pickDate() async {}

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    // TODO F3, in this order:
    // 1. no date picked: SnackBar "Please pick a date." and stop.
    // 2. await ensureLoggedIn(context); stop when it returns false.
    // 3. build a Workshop from the state variables and call
    //    ApiService.createWorkshop with the token from AuthState.
    // 4. success: SnackBar "Workshop created!" and pushReplacement to
    //    WorkshopListPage.
    // 5. ApiException 401: log out, SnackBar "Your login expired. Please log
    //    in again." Other ApiException: SnackBar "Could not save: <errors>"
    //    using the error messages from the JSON body.
    // Keep the Save button disabled while _isSubmitting is true.
    debugPrint('$_title $_category $_price $_capacity $_date $_isOnline '
        '$_description $_isSubmitting');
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
              // TODO F1: the inputs from the soal table, in this order:
              // Title, Category, Price (Rp), Capacity, date row with a
              // "Pick date" button (calls _pickDate), "Online workshop" switch,
              // Description (optional).
              TextButton(onPressed: _pickDate, child: const Text('Pick date')),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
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

### `lib/screens/login_page.dart`

```dart
import 'package:material_ui/material_ui.dart';

/// Returns true when the user is logged in, opening [LoginPage] if needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  // TODO C4: if AuthState says we are logged in, return true. Otherwise push
  // LoginPage, wait for the bool it pops with, and return it (false if null).
  return false;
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

    // TODO C3: log in through AuthState with _username and _password.
    // - success: Navigator.pop(context, true)
    // - ApiException: SnackBar "Login failed (<status code>)."
    // - any other error: SnackBar "Could not reach the server."
    // - always: _isSubmitting back to false.
    // Remember `if (!mounted) return;` after every await.
    debugPrint('$_username $_password');
    setState(() => _isSubmitting = false);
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
                // TODO C3: error "Username cannot be empty."
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                onChanged: (value) => _password = value,
                // TODO C3: error "Password cannot be empty."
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
import 'package:workshop_hub/models/workshop.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';

class WorkshopDetailPage extends StatelessWidget {
  const WorkshopDetailPage({super.key, required this.workshop});

  final Workshop workshop;

  Future<void> _delete(BuildContext context) async {
    // TODO E3: ask "Delete this workshop?" in an AlertDialog with "Cancel"
    // and "Delete". On Delete, call ApiService.deleteWorkshop with the token.
    // - success: SnackBar "Workshop deleted." and pop this page with true
    // - ApiException: SnackBar "Could not delete (<status code>)."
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
    // TODO E2: true only when logged in AND the username is workshop.host.
    const isHost = false;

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
import 'package:workshop_hub/widgets/left_drawer.dart';

const List<String> workshopCategories = [
  'Planting',
  'Composting',
  'Harvesting',
  'Seeds',
];

String formatDate(DateTime d) => d.toIso8601String().substring(0, 10);

// TODO D1: "Free" when the price is 0, otherwise "Rp <price>" with no
// decimals, for example "Rp 25000".
String formatPrice(double price) => '$price';

class WorkshopListPage extends StatefulWidget {
  const WorkshopListPage({super.key});

  @override
  State<WorkshopListPage> createState() => _WorkshopListPageState();
}

class _WorkshopListPageState extends State<WorkshopListPage> {
  // TODO D2: the chosen category (null = all) and a Future<List<Workshop>>
  // started in initState.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workshops'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      // TODO D3: a Column with
      // 1. a "Category" dropdown with "All" plus workshopCategories; changing
      //    it loads the list again for that category,
      // 2. an Expanded FutureBuilder: spinner while loading, the error and a
      //    "Retry" button on error, "No workshops found." when empty,
      //    otherwise a ListView.builder of Cards (ListTile: title, subtitle
      //    "<category> · <YYYY-MM-DD>", trailing formatPrice). Pull down to
      //    refresh with a RefreshIndicator.
      // TODO E1: tapping a card pushes WorkshopDetailPage(workshop: ...) and
      // reloads the list when the page pops with true.
      body: const Center(child: Text('TODO D3')),
    );
  }
}
```

### `lib/services/api_service.dart`

```dart
// TODO B: you will need these imports.
// import 'dart:convert';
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
  /// Call this after every request. It throws an ApiException when the
  /// status code is not 2xx.
  static void _check(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  // TODO B1: GET /api/v1/workshops/ . When category is not null, add
  // ?category=<category> to the URL. Return a List<Workshop>.
  static Future<List<Workshop>> fetchWorkshops({String? category}) async {
    throw UnimplementedError('TODO B1');
  }

  // TODO B2: POST /api/v1/auth/token/ with a JSON body
  // {"username": ..., "password": ...}. Return the "token" from the answer.
  static Future<String> login(String username, String password) async {
    throw UnimplementedError('TODO B2');
  }

  // TODO B3: POST /api/v1/workshops/ with workshop.toJson() as the JSON body
  // and the header Authorization: Token <token>. Return the created Workshop.
  static Future<Workshop> createWorkshop(Workshop workshop, String token) async {
    throw UnimplementedError('TODO B3');
  }

  // TODO B4: DELETE /api/v1/workshops/<id>/ with the Authorization header.
  static Future<void> deleteWorkshop(int id, String token) async {
    throw UnimplementedError('TODO B4');
  }
}
```

### `lib/services/auth_state.dart`

```dart
import 'package:flutter/foundation.dart';

/// Keeps the login token in memory and tells listening widgets when it changes.
class AuthState extends ChangeNotifier {
  String? _token;
  String? _username;

  String? get token => _token;
  String? get username => _username;
  bool get isLoggedIn => _token != null;

  // TODO C1: get a token with ApiService.login, store the token and the
  // username, then tell the listeners.
  Future<void> login(String username, String password) async {
    throw UnimplementedError('TODO C1');
  }

  // TODO C1: forget the token and the username, then tell the listeners.
  void logout() {}
}
```

### `lib/widgets/left_drawer.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:workshop_hub/screens/workshop_list_page.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Workshop Hub',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                // TODO G1: show "Logged in as <username>" or "Not logged in".
                Text('Not logged in', style: TextStyle(color: Colors.white)),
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
          // TODO G1: "Add Workshop" (pushReplacement to AddWorkshopPage).
          // TODO G1: "Login" when logged out (close the drawer, then push
          // LoginPage) or "Logout" when logged in (log out, close the drawer,
          // SnackBar "Logged out.").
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

## Backend

### `manage.py`

```python
#!/usr/bin/env python
import os
import sys


def main():
    os.environ.setdefault("DJANGO_SETTINGS_MODULE", "quizserver.settings")
    from django.core.management import execute_from_command_line

    execute_from_command_line(sys.argv)


if __name__ == "__main__":
    main()
```

### `quizserver/__init__.py`

```python

```

### `quizserver/settings.py`

```python
import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

# Local practice server only. Never use this key or DEBUG=True in production.
SECRET_KEY = os.environ.get("SECRET_KEY", "dev-only-not-secret")
DEBUG = True
ALLOWED_HOSTS = ["localhost", "127.0.0.1", "10.0.2.2"]

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "corsheaders",
    "rest_framework",
    "rest_framework.authtoken",
    "workshops",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "corsheaders.middleware.CorsMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "quizserver.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "quizserver.wsgi.application"

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / "db.sqlite3",
    }
}

LANGUAGE_CODE = "en-us"
TIME_ZONE = "Asia/Jakarta"
USE_I18N = True
USE_TZ = True
STATIC_URL = "static/"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

# Flutter on Chrome needs CORS.
CORS_ALLOW_ALL_ORIGINS = True

# Flutter sends "Authorization: Token <key>", so no CSRF is needed.
REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": [
        "rest_framework.authentication.TokenAuthentication",
    ],
    "DEFAULT_PERMISSION_CLASSES": [
        "rest_framework.permissions.IsAuthenticatedOrReadOnly",
    ],
}
```

### `quizserver/urls.py`

```python
from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/v1/", include("workshops.urls")),
]
```

### `quizserver/wsgi.py`

```python
import os

from django.core.wsgi import get_wsgi_application

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "quizserver.settings")
application = get_wsgi_application()
```

### `requirements.txt`

```text
django~=5.2
djangorestframework~=3.16
django-cors-headers
```

### `workshops/__init__.py`

```python

```

### `workshops/admin.py`

```python
from django.contrib import admin

from .models import Workshop

admin.site.register(Workshop)
```

### `workshops/apps.py`

```python
from django.apps import AppConfig


class WorkshopsConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "workshops"
```

### `workshops/migrations/0001_initial.py`

```python
# Generated by Django 5.2.18 on 2026-12-01 17:28

import django.db.models.deletion
from django.conf import settings
from django.db import migrations, models


class Migration(migrations.Migration):

    initial = True

    dependencies = [
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.CreateModel(
            name='Workshop',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.CharField(max_length=80)),
                ('category', models.CharField(choices=[('Planting', 'Planting'), ('Composting', 'Composting'), ('Harvesting', 'Harvesting'), ('Seeds', 'Seeds')], max_length=20)),
                ('price', models.DecimalField(decimal_places=2, max_digits=8)),
                ('date', models.DateField()),
                ('capacity', models.PositiveIntegerField()),
                ('is_online', models.BooleanField(default=False)),
                ('description', models.TextField(blank=True)),
                ('created_at', models.DateTimeField(auto_now_add=True)),
                ('host', models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='workshops', to=settings.AUTH_USER_MODEL)),
            ],
            options={
                'ordering': ['date'],
            },
        ),
    ]
```

### `workshops/migrations/0002_seed_workshops.py`

```python
import datetime
from decimal import Decimal

from django.contrib.auth.hashers import make_password
from django.db import migrations

# Practice accounts for this local mock only.
USERS = [("student", "pbp-quiz3"), ("gardener", "pbp-quiz3")]

WORKSHOPS = [
    ("gardener", "Balcony Tomatoes 101", "Planting", "25000.00", datetime.date(2027, 1, 9), 20, False,
     "Grow tomatoes in pots on a small balcony."),
    ("gardener", "Compost From Kitchen Scraps", "Composting", "0.00", datetime.date(2027, 1, 16), 50, True,
     "A free online session about home compost."),
    ("gardener", "Saving Chili Seeds", "Seeds", "15000.00", datetime.date(2027, 1, 23), 15, False, ""),
    ("student", "Harvest Day at the Faculty Garden", "Harvesting", "10000.00", datetime.date(2027, 2, 6), 30, False,
     "Bring a bag. We pick what is ready and share it."),
]


def seed(apps, schema_editor):
    User = apps.get_model("auth", "User")
    Workshop = apps.get_model("workshops", "Workshop")
    users = {}
    for username, password in USERS:
        users[username] = User.objects.create(username=username, password=make_password(password))
    for host, title, category, price, date, capacity, online, description in WORKSHOPS:
        Workshop.objects.create(
            host=users[host],
            title=title,
            category=category,
            price=Decimal(price),
            date=date,
            capacity=capacity,
            is_online=online,
            description=description,
        )


def unseed(apps, schema_editor):
    apps.get_model("auth", "User").objects.filter(username__in=[u for u, _ in USERS]).delete()


class Migration(migrations.Migration):
    dependencies = [
        ("workshops", "0001_initial"),
        ("auth", "0012_alter_user_first_name_max_length"),
    ]
    operations = [migrations.RunPython(seed, unseed)]
```

### `workshops/migrations/__init__.py`

```python

```

### `workshops/models.py`

```python
from django.conf import settings
from django.db import models


class Workshop(models.Model):
    CATEGORY_CHOICES = [
        ("Planting", "Planting"),
        ("Composting", "Composting"),
        ("Harvesting", "Harvesting"),
        ("Seeds", "Seeds"),
    ]

    host = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="workshops"
    )
    title = models.CharField(max_length=80)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES)
    price = models.DecimalField(max_digits=8, decimal_places=2)
    date = models.DateField()
    capacity = models.PositiveIntegerField()
    is_online = models.BooleanField(default=False)
    description = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["date"]

    def __str__(self):
        return self.title
```

### `workshops/serializers.py`

```python
import datetime

from rest_framework import serializers

from .models import Workshop


class WorkshopSerializer(serializers.ModelSerializer):
    host = serializers.ReadOnlyField(source="host.username")

    class Meta:
        model = Workshop
        fields = [
            "id",
            "title",
            "category",
            "price",
            "date",
            "capacity",
            "is_online",
            "description",
            "host",
        ]
        read_only_fields = ["id", "host"]

    def validate_price(self, value):
        if value < 0:
            raise serializers.ValidationError("Price cannot be negative.")
        return value

    def validate_capacity(self, value):
        if not 1 <= value <= 100:
            raise serializers.ValidationError("Capacity must be between 1 and 100.")
        return value

    def validate_date(self, value):
        if value < datetime.date.today():
            raise serializers.ValidationError("Date cannot be in the past.")
        return value
```

### `workshops/tests.py`

```python
from rest_framework.test import APITestCase

LIST = "/api/v1/workshops/"


class WorkshopApiTests(APITestCase):
    def login(self, username="student"):
        response = self.client.post(
            "/api/v1/auth/token/", {"username": username, "password": "pbp-quiz3"}, format="json"
        )
        self.assertEqual(response.status_code, 200)
        token = response.json()["token"]
        self.client.credentials(HTTP_AUTHORIZATION=f"Token {token}")

    def payload(self, **changes):
        data = {
            "title": "Herb Spiral",
            "category": "Planting",
            "price": "5000.50",
            "date": "2030-01-01",
            "capacity": 10,
            "is_online": False,
            "description": "",
        }
        data.update(changes)
        return data

    def test_list_is_public_and_price_is_a_string(self):
        response = self.client.get(LIST)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()), 4)
        self.assertIsInstance(response.json()[0]["price"], str)

    def test_filter_by_category(self):
        response = self.client.get(LIST, {"category": "Seeds"})
        self.assertEqual([w["category"] for w in response.json()], ["Seeds"])

    def test_create_needs_token(self):
        self.assertEqual(self.client.post(LIST, self.payload(), format="json").status_code, 401)
        self.login()
        response = self.client.post(LIST, self.payload(), format="json")
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.json()["host"], "student")

    def test_create_validates(self):
        self.login()
        response = self.client.post(
            LIST, self.payload(capacity=0, date="2020-01-01", price="-1"), format="json"
        )
        self.assertEqual(response.status_code, 400)
        self.assertEqual(set(response.json()), {"capacity", "date", "price"})

    def test_only_host_can_delete(self):
        workshops = self.client.get(LIST).json()
        others = next(w for w in workshops if w["host"] == "gardener")
        mine = next(w for w in workshops if w["host"] == "student")
        self.login()
        self.assertEqual(self.client.delete(f"{LIST}{others['id']}/").status_code, 403)
        self.assertEqual(self.client.delete(f"{LIST}{mine['id']}/").status_code, 204)

    def test_wrong_password(self):
        response = self.client.post(
            "/api/v1/auth/token/", {"username": "student", "password": "nope"}, format="json"
        )
        self.assertEqual(response.status_code, 400)
```

### `workshops/urls.py`

```python
from django.urls import path
from rest_framework.authtoken import views as authtoken_views

from . import views

urlpatterns = [
    path("auth/token/", authtoken_views.obtain_auth_token, name="api_token_auth"),
    path("workshops/", views.workshop_list, name="workshop_list"),
    path("workshops/<int:pk>/", views.workshop_detail, name="workshop_detail"),
]
```

### `workshops/views.py`

```python
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.decorators import api_view
from rest_framework.response import Response

from .models import Workshop
from .serializers import WorkshopSerializer


@api_view(["GET", "POST"])
def workshop_list(request):
    if request.method == "GET":
        workshops = Workshop.objects.select_related("host")
        category = request.query_params.get("category")
        if category:
            workshops = workshops.filter(category=category)
        return Response(WorkshopSerializer(workshops, many=True).data)

    serializer = WorkshopSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    serializer.save(host=request.user)
    return Response(serializer.data, status=status.HTTP_201_CREATED)


@api_view(["GET", "DELETE"])
def workshop_detail(request, pk):
    workshop = get_object_or_404(Workshop.objects.select_related("host"), pk=pk)

    if request.method == "GET":
        return Response(WorkshopSerializer(workshop).data)

    if workshop.host != request.user:
        return Response(
            {"detail": "Only the host can delete this workshop."},
            status=status.HTTP_403_FORBIDDEN,
        )
    workshop.delete()
    return Response(status=status.HTTP_204_NO_CONTENT)
```

{% endraw %}
