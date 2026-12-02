---
title: "Mock 2: Workshop Hub"
parent: Mock quizzes
nav_order: 2
---

# Mock Quiz 2: Workshop Hub

**Time:** 90 minutes. **Total:** 100 points. Close to the real quiz: Tutorial 9 forms and navigation plus Tutorial 10 integration (GET, POST with a token, DELETE).

[Download mock2.zip](../downloads/mock2.zip){: .btn .btn-primary } [See all files](files.md){: .btn }

You get:
- `backend/`: a finished Django REST Framework server. Do not change it, only run it.
- `workshop_hub/`: a Flutter app with `// TODO` comments named after the parts below (A1, B2, ...).

Exact texts in quotes ("...") must match, because the self-check tests look for them.

## Setup (not graded, about 5 min)

Backend (terminal 1):

```bash
cd backend
python -m venv env
source env/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

On Windows the activate line is `env\Scripts\activate`. `migrate` also adds 4 workshops and two practice accounts:

| Username | Password | Hosts |
|---|---|---|
| `student` | `pbp-quiz3` | "Harvest Day at the Faculty Garden" |
| `gardener` | `pbp-quiz3` | the other three |

These accounts only exist in your local practice database.

Check: open http://127.0.0.1:8000/api/v1/workshops/ and you should see 4 workshops.

Flutter (terminal 2):

```bash
cd workshop_hub
flutter pub get
flutter run -d chrome
```

API:

| Method | URL | Auth | Answer |
|---|---|---|---|
| GET | `/api/v1/workshops/` | none | 200, list. Add `?category=Seeds` to filter |
| GET | `/api/v1/workshops/<id>/` | none | 200, one workshop |
| POST | `/api/v1/workshops/` | `Authorization: Token <key>` | 201, the new workshop. 400 with errors per field. 401 without a token |
| DELETE | `/api/v1/workshops/<id>/` | `Authorization: Token <key>` | 204. 403 when you are not the host |
| POST | `/api/v1/auth/token/` | none | 200 `{"token": "..."}`. 400 when the password is wrong |

One workshop:

```json
{"id": 1, "title": "Balcony Tomatoes 101", "category": "Planting", "price": "25000.00", "date": "2027-01-09", "capacity": 20, "is_online": false, "description": "Grow tomatoes in pots on a small balcony.", "host": "gardener"}
```

Server rules for POST: price 0 or more, capacity 1 to 100, date not in the past, title at most 80 characters, category one of Planting, Composting, Harvesting, Seeds.

---

## Part A: Model (10 points)

File: `lib/models/workshop.dart`

1. **(6) A1.** `Workshop.fromJson` by hand. `price` arrives as a string, so turn it into a `double`. `date` becomes a `DateTime`. `description` and `host` may be missing, so use `''`.
2. **(4) A2.** `toJson()` for POST: every field except `id` and `host`. `price` as a string with 2 decimals (`"5000.50"`), `date` as `"YYYY-MM-DD"`.

## Part B: API service (15 points)

File: `lib/services/api_service.dart`. Every method calls `_check(response)` so a wrong status code throws an `ApiException`.

3. **(4) B1.** `fetchWorkshops({String? category})`.
4. **(3) B2.** `login(username, password)` returns the token.
5. **(5) B3.** `createWorkshop(workshop, token)` sends JSON with the `Content-Type` and `Authorization: Token <token>` headers.
6. **(3) B4.** `deleteWorkshop(id, token)`.

## Part C: Login with provider (15 points)

Files: `lib/services/auth_state.dart`, `lib/main.dart`, `lib/screens/login_page.dart`

7. **(4) C1.** `AuthState.login` stores the token and the username and calls `notifyListeners()`. `logout` clears both and calls `notifyListeners()`.
8. **(2) C2.** In `main()`, wrap the app in a `ChangeNotifierProvider` that creates `AuthState`.
9. **(6) C3.** Login form: "Username cannot be empty." and "Password cannot be empty." validators. `_submit` logs in through `AuthState`. Success pops the page with `true`. A wrong password shows the SnackBar "Login failed (400).". No server shows "Could not reach the server.".
10. **(3) C4.** `ensureLoggedIn(context)` returns `true` right away when logged in. Otherwise it pushes `LoginPage` and returns what the page popped with (`false` when it popped with nothing).

## Part D: Workshop list (20 points)

File: `lib/screens/workshop_list_page.dart`

11. **(2) D1.** `formatPrice`: "Free" for 0, otherwise "Rp 25000" (no decimals).
12. **(18) D2, D3.** Start the request in `initState`. The body is a `Column` with:
    - a `DropdownButtonFormField` labeled "Category" with "All" plus the four categories. Picking one loads the list again with `?category=`; "All" loads everything,
    - below it, an `Expanded` `FutureBuilder`: a spinner while loading, the error and a "Retry" button on error, "No workshops found." when empty, otherwise a `ListView.builder` of `Card`s. Each `ListTile` shows the title, "<category> · <YYYY-MM-DD>" as the subtitle and `formatPrice` as the trailing text,
    - pull down to refresh (`RefreshIndicator`).

## Part E: Detail and delete (10 points)

Files: `lib/screens/workshop_list_page.dart`, `lib/screens/workshop_detail_page.dart`

13. **(3) E1.** Tapping a card opens `WorkshopDetailPage(workshop: w)` with `Navigator.push`. When the detail page pops with `true`, reload the list.
14. **(2) E2.** Show the "Delete" button only when the user is logged in **and** their username equals `workshop.host`. Use `context.watch<AuthState>()` so it updates after login.
15. **(5) E3.** "Delete" asks "Delete this workshop?" in an `AlertDialog` with "Cancel" and "Delete". On Delete, call the API. Success: SnackBar "Workshop deleted." and pop the page with `true`. `ApiException`: SnackBar "Could not delete (<status code>)." To test the 403, log in as `student`, then temporarily show the button on a workshop by `gardener`.

## Part F: Add Workshop form (25 points)

File: `lib/screens/add_workshop_page.dart`

16. **(12) F1.** The inputs, in this order:

    | Input | Widget | Rule and exact error message |
    |---|---|---|
    | Title | `TextFormField`, label "Title" | Required: "Title cannot be empty." At most 80: "Title must be at most 80 characters." |
    | Category | `DropdownButtonFormField<String>`, label "Category" | The four categories, starts at "Planting" |
    | Price | `TextFormField`, label "Price (Rp)", decimal keyboard | A number 0 or more: "Enter a valid price." |
    | Capacity | `TextFormField`, label "Capacity", number keyboard | Whole number 1 to 100: "Capacity must be between 1 and 100." |
    | Date | A `Row`: text "No date chosen" or "Date: YYYY-MM-DD", and a "Pick date" button | Checked in F3 |
    | Online | `SwitchListTile`, title "Online workshop" | Starts off |
    | Description | `TextFormField`, label "Description (optional)", 3 lines | At most 200: "Description must be at most 200 characters." |

17. **(3) F2.** `_pickDate` opens `showDatePicker` from today up to 2 years ahead.
18. **(10) F3.** `_save`, in this order: validate; no date gives "Please pick a date."; then `ensureLoggedIn`; then POST. Success: SnackBar "Workshop created!" and `pushReplacement` to the list. 401: log out and show "Your login expired. Please log in again.". Other errors: "Could not save: " plus the server's messages (for example "Could not save: Date cannot be in the past."). The Save button is disabled while sending.

## Part G: Drawer and clean up (5 points)

19. **(3) G1.** The drawer header shows "Logged in as <username>" or "Not logged in". Add "Add Workshop" (`pushReplacement`) and either "Login" (close the drawer, then push `LoginPage`) or "Logout" (log out, close the drawer, SnackBar "Logged out.").
20. **(2)** `flutter analyze` shows "No issues found!" and no `// TODO` comments are left.

---

## Self-check

```bash
flutter test
```

`test/check_test.dart` checks parts A, C3 and F. It fails until those are done. It does not test the network, so also click through the app with the backend running.

When you are done, compare with [the solution](../solutions/mock-2.md).
