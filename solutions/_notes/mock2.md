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
