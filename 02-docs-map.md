---
title: Docs map
nav_order: 3
---

# Docs map


{: .warning }
> **Only use what the quiz allows.** The official rules list the SCELE slides, the Django docs, localhost:8000 and W3Schools. If the TA confirms Flutter docs are allowed for Quiz 3, use this map. If not, use only the rows marked **Django** and the SCELE slides, and rely on the [cheat-sheet](03-cheat-sheet.md).
>
> All links below were checked and load (2 Dec 2026).

How to use a page fast: press `Ctrl+F` (`Cmd+F` on a Mac) and type the search word in the table. On docs.flutter.dev cookbook pages, the full runnable code is in the **"Complete example"** or **"Interactive example"** box at the bottom. Copy that, then cut what you do not need.

## Tutorial sections (where each topic was taught)

The tutorial site is `https://pbp.cs.ui.ac.id/en/tutorial/tutorial-N.html` (N = 7, 8, 9, 10). Not on the allowed list, so use it tonight only.

| Topic | Tutorial | Section to jump to |
|---|---|---|
| DRF serializer, `@api_view`, permissions | Tutorial 7 | "Introduction to Django REST Framework", then Step 1 to Step 4 |
| Running Django (venv, migrate, runserver) | Tutorial 7 | Step 1: Installing DRF |
| Widgets, Stateless vs Stateful, Card, GridView, SnackBar | Tutorial 8 | menu.dart, InfoCard, ItemCard |
| push / pop / pushReplacement | Tutorial 9 | Navigation |
| Column, Row, Expanded, ListView, GridView | Tutorial 9 | Layouts |
| Form, TextFormField, validator, Dropdown | Tutorial 9 | Form and input widgets (project_form.dart) |
| AlertDialog with the entered data | Tutorial 9 | Displaying data |
| Drawer | Tutorial 9 | Drawer |
| Moving files into screens/ and widgets/ | Tutorial 9 | Refactor |
| CORS, token auth, ALLOWED_HOSTS | Tutorial 10 | Part 1: Preparing the Django Backend |
| 10.0.2.2, INTERNET permission, http, provider | Tutorial 10 | Part 2 |
| Model with fromJson / toJson | Tutorial 10 | Step 2.3 |
| ApiClient, http GET and POST | Tutorial 10 | Part 3, Step 3.1 |
| FutureBuilder loading / error / empty | Tutorial 10 | Step 3.2 |
| AuthState, LoginScreen, Token header | Tutorial 10 | Part 4 |

## Flutter: layout and input widgets

| What | URL | Page name | Search for | What to copy |
|---|---|---|---|---|
| Layout widget list | https://docs.flutter.dev/ui/widgets/layout | Layout widgets | `Expanded`, `Padding`, `GridView` | Nothing to copy, click a widget name to get to its API page |
| Input widget list | https://docs.flutter.dev/ui/widgets/input | Input widgets | `Form`, `TextFormField`, `Checkbox` | Click through to the API page |
| Building layouts tutorial | https://docs.flutter.dev/ui/layout | Layouts in Flutter | `Row`, `Column`, `mainAxisAlignment` | The "Aligning widgets" and "Sizing widgets" snippets |
| ListView | https://api.flutter.dev/flutter/widgets/ListView-class.html | ListView class | `ListView.builder` | The `ListView.builder(itemCount:..., itemBuilder:...)` sample |
| GridView | https://api.flutter.dev/flutter/widgets/GridView-class.html | GridView class | `GridView.count` | The `GridView.count(crossAxisCount: 2, ...)` sample |
| Basic list cookbook | https://docs.flutter.dev/cookbook/lists/basic-list | Use lists | `ListTile` | Interactive example |
| Long lists cookbook | https://docs.flutter.dev/cookbook/lists/long-lists | Work with long lists | `itemBuilder` | Step 2 `ListView.builder` |
| Grid cookbook | https://docs.flutter.dev/cookbook/lists/grid-lists | Create a grid list | `GridView.count` | Interactive example |

## Flutter: forms

| What | URL | Page name | Search for | What to copy |
|---|---|---|---|---|
| Form + validation | https://docs.flutter.dev/cookbook/forms/validation | Build a form with validation | `GlobalKey<FormState>`, `validator` | The full `MyCustomForm` example: Form, key, TextFormField with validator, ElevatedButton calling `validate()` |
| Reading a field | https://docs.flutter.dev/cookbook/forms/retrieve-input | Retrieve the value of a text field | `TextEditingController` | Step 1 to 3 (controller, `dispose`, `controller.text`) |
| Reacting to typing | https://docs.flutter.dev/cookbook/forms/text-field-changes | Handle changes to a text field | `onChanged` | The `onChanged: (text) {...}` snippet |
| TextFormField | https://api.flutter.dev/flutter/material/TextFormField-class.html | TextFormField class | `keyboardType`, `obscureText` | The sample at the top |
| Dropdown | https://api.flutter.dev/flutter/material/DropdownButtonFormField-class.html | DropdownButtonFormField class | `initialValue`, `items` | Constructor list (use `initialValue`, not `value`, on new Flutter) |
| Checkbox | https://api.flutter.dev/flutter/material/CheckboxListTile-class.html | CheckboxListTile class | `onChanged` | The first sample |
| Switch | https://api.flutter.dev/flutter/material/SwitchListTile-class.html | SwitchListTile class | `value` | The first sample |
| Date picker | https://api.flutter.dev/flutter/material/showDatePicker.html | showDatePicker function | `firstDate` | The signature: `context`, `initialDate`, `firstDate`, `lastDate` |

## Flutter: navigation, drawer, feedback

| What | URL | Page name | Search for | What to copy |
|---|---|---|---|---|
| push and pop | https://docs.flutter.dev/cookbook/navigation/navigation-basics | Navigate to a new screen and back | `Navigator.push`, `MaterialPageRoute` | Interactive example (FirstRoute / SecondRoute) |
| Passing data to a page | https://docs.flutter.dev/cookbook/navigation/passing-data | Send data to a new screen | `DetailScreen` | The `DetailScreen(todo: todos[index])` part |
| Getting data back | https://docs.flutter.dev/cookbook/navigation/returning-data | Return data from a screen | `Navigator.pop(context, ...)` | `final result = await Navigator.push(...)` |
| Drawer | https://docs.flutter.dev/cookbook/design/drawer | Add a drawer to a screen | `DrawerHeader` | Interactive example: `Drawer(child: ListView(children: [DrawerHeader, ListTile...]))` |
| SnackBar | https://docs.flutter.dev/cookbook/design/snackbars | Display a snackbar | `ScaffoldMessenger` | Step 2 `ScaffoldMessenger.of(context).showSnackBar(...)` |
| AlertDialog | https://api.flutter.dev/flutter/material/AlertDialog-class.html | AlertDialog class | `showDialog` | The sample with `showDialog<String>(...)` |

## Flutter: data and the internet

| What | URL | Page name | Search for | What to copy |
|---|---|---|---|---|
| GET + FutureBuilder | https://docs.flutter.dev/cookbook/networking/fetch-data | Fetch data from the internet | `fromJson`, `FutureBuilder`, `initState` | Step 2 (http.get), Step 3 (`Album.fromJson`), Step 4 (`FutureBuilder`) |
| POST | https://docs.flutter.dev/cookbook/networking/send-data | Send data to the internet | `http.post`, `jsonEncode` | Step 2 `createAlbum` with headers and body |
| JSON | https://docs.flutter.dev/data-and-backend/serialization/json | JSON and serialization | `factory User.fromJson` | "Serializing JSON inside model classes": the `User` class with `fromJson` and `toJson` |
| FutureBuilder | https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html | FutureBuilder class | `snapshot.hasError` | The sample with three states |

## Dart language

| What | URL | Page name | Search for |
|---|---|---|---|
| Language tour | https://dart.dev/language | Introduction to Dart | `class`, `async` |
| Null safety | https://dart.dev/null-safety | Sound null safety | `?`, `!`, `late`, `??` |
| async / await | https://dart.dev/libraries/async/async-await | Asynchronous programming | `Future`, `await` |
| Classes | https://dart.dev/language/classes | Classes | `final`, getters |
| Factory constructors | https://dart.dev/language/constructors | Constructors | `factory` (scroll to "Factory constructors") |

## Packages and tools

| What | URL | Search for / what to copy |
|---|---|---|
| http | https://pub.dev/packages/http | Readme "Using": `import 'package:http/http.dart' as http;` and `http.get(Uri.parse(...))` |
| provider | https://pub.dev/packages/provider | Readme: `MultiProvider`, `context.read<T>()`, `context.watch<T>()` |
| pbp_django_auth | https://pub.dev/packages/pbp_django_auth | Older years' `CookieRequest`. Not used in this year's tutorials. |
| quicktype | https://app.quicktype.io/ | Paste JSON on the left, choose Dart on the right. **Almost surely not allowed in the quiz.** Practise hand-written `fromJson` instead. |

## Django and DRF

| What | URL | Page name | Search for |
|---|---|---|---|
| **Django** settings | https://docs.djangoproject.com/en/5.2/ref/settings/ | Settings | `ALLOWED_HOSTS`, `INSTALLED_APPS` |
| **Django** manage.py commands | https://docs.djangoproject.com/en/5.2/ref/django-admin/ | django-admin and manage.py | `migrate`, `runserver`, `createsuperuser`, `loaddata` |
| DRF function views | https://www.django-rest-framework.org/tutorial/2-requests-and-responses/ | Tutorial 2: Requests and Responses | `@api_view` |
| DRF serializers | https://www.django-rest-framework.org/api-guide/serializers/ | Serializers | `ModelSerializer`, `fields` |
| DRF views | https://www.django-rest-framework.org/api-guide/views/ | Views | `@api_view`, `permission_classes` |
| DRF viewsets | https://www.django-rest-framework.org/api-guide/viewsets/ | ViewSets | `ModelViewSet` (not used in our tutorials) |
| DRF routers | https://www.django-rest-framework.org/api-guide/routers/ | Routers | `DefaultRouter`, `router.register` |
| DRF auth | https://www.django-rest-framework.org/api-guide/authentication/ | Authentication | `TokenAuthentication`, `obtain_auth_token` |
| DRF permissions | https://www.django-rest-framework.org/api-guide/permissions/ | Permissions | `IsAuthenticatedOrReadOnly` |
| W3Schools Django | https://www.w3schools.com/django/ | Django Tutorial | `runserver`, `migrate` |
