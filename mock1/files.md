---
title: "Mock 1: files"
parent: Mock quizzes
nav_order: 3
---

{% raw %}
## Flutter starter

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

  // TODO 7: Build a Plant from one JSON object of /api/v1/plants/.
  // Open http://127.0.0.1:8000/api/v1/plants/ to see the exact key names.
  // planted_on is a "YYYY-MM-DD" string and notes can be null.
  factory Plant.fromJson(Map<String, dynamic> json) {
    throw UnimplementedError('TODO 7');
  }
}
```

### `lib/screens/add_plant_page.dart`

```dart
import 'package:material_ui/material_ui.dart';

class AddPlantPage extends StatefulWidget {
  const AddPlantPage({super.key});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  // TODO 3: add a GlobalKey<FormState> and give it to the Form below.

  final List<String> _categories = ['Vegetable', 'Fruit', 'Herb', 'Flower'];

  String _name = '';
  int _amount = 0;
  String _category = 'Vegetable';
  bool _isIndoor = false;
  String _notes = '';

  void _save() {
    // TODO 4: validate the form. If it is valid, show an AlertDialog
    // titled "Plant saved!" listing every value, with an OK button that
    // closes the dialog and resets the form.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Plant'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      // TODO 5: add the LeftDrawer here.
      body: Form(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TODO 3: the five inputs from the soal, in this order:
              // Name, Amount, Category (dropdown), Grown indoors (checkbox),
              // Notes (optional). Use the state variables above.
              Text('$_name $_amount $_category $_isIndoor $_notes'),
              ElevatedButton(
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

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // TODO 1: three menu items, each with a DIFFERENT color:
  // "My Plants", "Add Plant" and "Logout".
  static const List<MenuItem> items = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Tracker'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      // TODO 5: add the LeftDrawer here.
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
            // TODO 1: show the items in a GridView with 3 columns, one
            // ItemCard per item. It sits inside a Column, so it needs
            // shrinkWrap: true.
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

class PlantListPage extends StatefulWidget {
  const PlantListPage({super.key});

  @override
  State<PlantListPage> createState() => _PlantListPageState();
}

class _PlantListPageState extends State<PlantListPage> {
  // TODO 9: keep a Future<List<Plant>> here and start it in initState.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Plants'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      // TODO 5: add the LeftDrawer here.
      // TODO 9: replace the body with a FutureBuilder that shows:
      // - a CircularProgressIndicator while loading,
      // - the error and a "Retry" button when it fails,
      // - "No plants yet." when the list is empty,
      // - otherwise a ListView.builder of Cards with a ListTile per plant
      //   (name as title, category and planted date as subtitle,
      //   "x<amount>" as trailing).
      body: const Center(child: Text('TODO 9')),
    );
  }
}
```

### `lib/services/api_service.dart`

```dart
// TODO 8: you will need these imports.
// import 'dart:convert';
// import 'package:http/http.dart' as http;
import 'package:plant_tracker/models/plant.dart';

/// Chrome: http://localhost:8000. Android emulator: http://10.0.2.2:8000.
/// Change it with --dart-define=API_BASE_URL=...
const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

class ApiService {
  // TODO 8: GET $baseUrl/api/v1/plants/ and return the list of plants.
  // Throw an Exception when the status code is not 200.
  static Future<List<Plant>> fetchPlants() async {
    throw UnimplementedError('TODO 8');
  }
}
```

### `lib/widgets/item_card.dart`

```dart
import 'package:material_ui/material_ui.dart';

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
      // TODO 2: use the item's own color as the background.
      color: Colors.grey,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // TODO 2: show a SnackBar "You pressed the <name> button!".
          // TODO 6: "Add Plant" opens AddPlantPage and "My Plants" opens
          // PlantListPage with Navigator.push (so Back returns home).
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

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: const [
          DrawerHeader(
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
          // TODO 5: Add three ListTiles: "Home", "Add Plant" and "My Plants".
          // Each one opens its page with Navigator.pushReplacement.
          // (You will need to remove the const before the list above.)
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

### `test/check_test.dart`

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

### `plants/__init__.py`

```python

```

### `plants/admin.py`

```python
from django.contrib import admin

from .models import Plant

admin.site.register(Plant)
```

### `plants/apps.py`

```python
from django.apps import AppConfig


class PlantsConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "plants"
```

### `plants/migrations/0001_initial.py`

```python
# Generated by Django 5.2.18 on 2026-12-01 17:24

from django.db import migrations, models


class Migration(migrations.Migration):

    initial = True

    dependencies = [
    ]

    operations = [
        migrations.CreateModel(
            name='Plant',
            fields=[
                ('id', models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('name', models.CharField(max_length=50)),
                ('category', models.CharField(choices=[('Vegetable', 'Vegetable'), ('Fruit', 'Fruit'), ('Herb', 'Herb'), ('Flower', 'Flower')], max_length=20)),
                ('amount', models.PositiveIntegerField()),
                ('is_indoor', models.BooleanField(default=False)),
                ('planted_on', models.DateField()),
                ('notes', models.TextField(blank=True, null=True)),
                ('created_at', models.DateTimeField(auto_now_add=True)),
            ],
            options={
                'ordering': ['-created_at'],
            },
        ),
    ]
```

### `plants/migrations/0002_seed_plants.py`

```python
import datetime

from django.db import migrations

SEED = [
    ("Tomato", "Vegetable", 4, False, datetime.date(2026, 11, 2), "Needs full sun."),
    ("Basil", "Herb", 2, True, datetime.date(2026, 11, 10), None),
    ("Strawberry", "Fruit", 6, False, datetime.date(2026, 10, 21), "Water every morning."),
    ("Chili", "Vegetable", 3, False, datetime.date(2026, 11, 15), None),
    ("Orchid", "Flower", 1, True, datetime.date(2026, 9, 30), "Gift from grandma's garden club."),
]


def add_plants(apps, schema_editor):
    Plant = apps.get_model("plants", "Plant")
    for name, category, amount, indoor, planted_on, notes in SEED:
        Plant.objects.create(
            name=name,
            category=category,
            amount=amount,
            is_indoor=indoor,
            planted_on=planted_on,
            notes=notes,
        )


def remove_plants(apps, schema_editor):
    apps.get_model("plants", "Plant").objects.all().delete()


class Migration(migrations.Migration):
    dependencies = [("plants", "0001_initial")]
    operations = [migrations.RunPython(add_plants, remove_plants)]
```

### `plants/migrations/__init__.py`

```python

```

### `plants/models.py`

```python
from django.db import models


class Plant(models.Model):
    CATEGORY_CHOICES = [
        ("Vegetable", "Vegetable"),
        ("Fruit", "Fruit"),
        ("Herb", "Herb"),
        ("Flower", "Flower"),
    ]

    name = models.CharField(max_length=50)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES)
    amount = models.PositiveIntegerField()
    is_indoor = models.BooleanField(default=False)
    planted_on = models.DateField()
    notes = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return self.name
```

### `plants/serializers.py`

```python
from rest_framework import serializers

from .models import Plant


class PlantSerializer(serializers.ModelSerializer):
    class Meta:
        model = Plant
        fields = ["id", "name", "category", "amount", "is_indoor", "planted_on", "notes"]
        read_only_fields = ["id"]

    def validate_amount(self, value):
        if value < 1:
            raise serializers.ValidationError("Amount must be at least 1.")
        return value
```

### `plants/tests.py`

```python
from rest_framework.test import APITestCase


class PlantApiTests(APITestCase):
    def test_list_has_seed_data(self):
        response = self.client.get("/api/v1/plants/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()), 5)

    def test_create_plant(self):
        payload = {
            "name": "Mint",
            "category": "Herb",
            "amount": 2,
            "is_indoor": True,
            "planted_on": "2026-12-01",
            "notes": None,
        }
        response = self.client.post("/api/v1/plants/", payload, format="json")
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.json()["name"], "Mint")

    def test_create_rejects_bad_amount(self):
        payload = {"name": "Mint", "category": "Herb", "amount": 0, "planted_on": "2026-12-01"}
        response = self.client.post("/api/v1/plants/", payload, format="json")
        self.assertEqual(response.status_code, 400)
        self.assertIn("amount", response.json())

    def test_detail(self):
        first = self.client.get("/api/v1/plants/").json()[0]
        response = self.client.get(f"/api/v1/plants/{first['id']}/")
        self.assertEqual(response.status_code, 200)
```

### `plants/urls.py`

```python
from django.urls import path

from . import views

urlpatterns = [
    path("plants/", views.plant_list, name="plant_list"),
    path("plants/<int:pk>/", views.plant_detail, name="plant_detail"),
]
```

### `plants/views.py`

```python
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.decorators import api_view
from rest_framework.response import Response

from .models import Plant
from .serializers import PlantSerializer


@api_view(["GET", "POST"])
def plant_list(request):
    if request.method == "GET":
        plants = Plant.objects.all()
        return Response(PlantSerializer(plants, many=True).data)

    serializer = PlantSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    serializer.save()
    return Response(serializer.data, status=status.HTTP_201_CREATED)


@api_view(["GET"])
def plant_detail(request, pk):
    plant = get_object_or_404(Plant, pk=pk)
    return Response(PlantSerializer(plant).data)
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
    "plants",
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

REST_FRAMEWORK = {
    "DEFAULT_PERMISSION_CLASSES": ["rest_framework.permissions.AllowAny"],
}
```

### `quizserver/urls.py`

```python
from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/v1/", include("plants.urls")),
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

{% endraw %}
