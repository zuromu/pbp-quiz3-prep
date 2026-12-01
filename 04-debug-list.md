---
title: Debug list
nav_order: 5
---

# Debug list


Read the **first red line** of the error. It usually names the file and line. Fix that one, then run again.

## Top 5 (the ones that eat the most time)

### 1. "XMLHttpRequest error" / "ClientException: Failed to fetch" on Chrome
This is CORS. The browser blocks the request because Django did not say it was allowed.
- In `settings.py`: `"corsheaders"` in `INSTALLED_APPS`, `"corsheaders.middleware.CorsMiddleware"` **above** `"django.middleware.common.CommonMiddleware"`, and `CORS_ALLOW_ALL_ORIGINS = True`.
- `pip install django-cors-headers` if it says "No module named corsheaders".
- Also check the Django server is actually running and the URL is right. A stopped server gives the same error.
- Open the URL in the browser by hand. If it does not load there, the problem is Django, not Flutter.

### 2. Which address: localhost, 127.0.0.1 or 10.0.2.2?
| Where Flutter runs | Base URL |
|---|---|
| Chrome / web-server (most likely in the lab) | `http://localhost:8000` or `http://127.0.0.1:8000` |
| Android emulator | `http://10.0.2.2:8000` (this means "the PC" from inside the emulator) |
| Real phone on Wi-Fi | `http://<PC IP>:8000` and run `python manage.py runserver 0.0.0.0:8000` |

### 3. "DisallowedHost" / "Invalid HTTP_HOST header" / 400 Bad Request
Add the host to `ALLOWED_HOSTS` in `settings.py`: `["localhost", "127.0.0.1", "10.0.2.2"]`. Save, the server reloads by itself.

### 4. "A RenderFlex overflowed by 42 pixels on the bottom/right"
Yellow-black stripes.
- Bottom (Column too tall, often with the keyboard open): wrap the Column in `SingleChildScrollView`, or use `ListView`.
- Right (Row too wide): wrap the long child in `Expanded` (or `Flexible`). Long text: `Text(..., overflow: TextOverflow.ellipsis)`.

### 5. "Vertical viewport was given unbounded height"
A `ListView` or `GridView` inside a `Column`. Fix one of:
- wrap it in `Expanded(child: ListView(...))`, or
- give it `shrinkWrap: true` and `physics: const NeverScrollableScrollPhysics()` (inside a scrolling parent).

## Django side

| Error | Fix |
|---|---|
| `No module named django` / `rest_framework` | venv not active. Activate it (`env\Scripts\activate` on Windows), then `pip install -r requirements.txt`. |
| `'python' is not recognized` | Try `py` (Windows) or `python3` (Mac). |
| `no such table: main_plant` | Run `python manage.py migrate`. If you changed a model: `makemigrations` then `migrate`. |
| `Port 8000 is already in use` | Another server is running. Close it with `Ctrl+C`, or use `runserver 8001` and change the Flutter base URL. |
| 403 "CSRF Failed" on POST | You are using SessionAuthentication from Flutter. Send `Authorization: Token <key>` instead, and make sure `TokenAuthentication` is in the auth classes. |
| 401 "Authentication credentials were not provided" | Missing header or not logged in. Check the header spelling: `'Authorization': 'Token $token'` (with a space after Token). |
| 400 with `{"name": ["This field is required."]}` | Your JSON key names do not match the serializer. Print `jsonEncode(...)` and compare. |
| 404 | URL wrong. Missing trailing `/`, or the wrong prefix (`/api/v1/`). Check `urls.py`. |
| 405 Method Not Allowed | The view's `@api_view([...])` does not list that method. |
| 500 | Look at the Django terminal. The traceback is there. |

## Flutter side

| Error | Fix |
|---|---|
| `Null check operator used on a null value` | A `!` on something null. Often `_formKey.currentState!` when the Form has no `key: _formKey`, or `snapshot.data!` before it loaded. Use `?? defaultValue`. |
| `type 'Null' is not a subtype of type 'String'` | A JSON field is null or missing. Make the field `String?` and use `as String?`, or check the key spelling. |
| `type 'String' is not a subtype of type 'double'` | Django sends Decimals as strings. Use `double.parse(json['price'] as String)`. |
| `type 'int' is not a subtype of type 'double'` | Use `(json['x'] as num).toDouble()`. |
| `_InternalLinkedHashMap is not a subtype of List` | The API returned an object (maybe `{"results": [...]}` with pagination, or an error). Use `data['results']`, or print `response.body`. |
| `setState() called after dispose()` | You called setState after the page closed (after an `await`). Add `if (!mounted) return;` before it. |
| `setState() or markNeedsBuild() called during build` | You called setState (or showed a SnackBar / pushed a route) directly inside `build`. Move it into `onPressed`, `initState`, or `WidgetsBinding.instance.addPostFrameCallback`. |
| `No MaterialLocalizations found` / `No Scaffold widget found` / `No Directionality widget` | The widget is not under `MaterialApp` / `Scaffold`. Wrap the app in `MaterialApp(home: ...)`. For a SnackBar in the same `build` as the Scaffold, use a `Builder` to get a context below the Scaffold. |
| `Navigator operation requested with a context that does not include a Navigator` | Same cause: the context is above `MaterialApp`. Use the context inside a page widget. |
| Dropdown error: "There should be exactly one item with value ..." | The `initialValue` is not in the `items` list (check spelling and case). |
| `Undefined name 'X'` / `isn't a type` | Missing import. Hover in VS Code, use the light bulb (`Ctrl+.`) to add it. |
| Page shows old data after you changed code | Hot reload (`r`) does not rerun `main()` or `initState()`. Use hot restart (`R`). After changing `pubspec.yaml` or Android files, stop (`q`) and run again. |
| FutureBuilder keeps reloading / spams the server | You created the Future inside `build`. Make it in `initState`. |
| Dialog closes the page too | `Navigator.pop(context)` was called twice, or with the page's context. Use the `context` given to the dialog's `builder`. |
| Android emulator: `SocketException` / connection refused | Use `10.0.2.2`, add `<uses-permission android:name="android.permission.INTERNET" />` to `android/app/src/main/AndroidManifest.xml`, and `android:usesCleartextTraffic="true"` in `<application>` for http. Then full restart. |
| `flutter pub get` fails in the lab (no internet) | Do not add new packages. Use only what the template already has. Write `fromJson` by hand instead of json_serializable. |

## Hot reload vs hot restart vs full restart

| What you changed | Do |
|---|---|
| Inside `build` (text, colors, layout) | `r` hot reload |
| `initState`, `main()`, a global variable, a new `const` | `R` hot restart |
| `pubspec.yaml`, AndroidManifest, native files | `q` then `flutter run` again |

On Chrome, hot reload may not exist, so `R` (restart) is the normal one.
