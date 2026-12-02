---
title: "Mock 1: Plant Tracker"
parent: Mock quizzes
nav_order: 1
---

# Mock Quiz 1: Plant Tracker


**Time:** 60 minutes. **Total:** 100 points. Easier than the real quiz, focused on Tutorial 8 and 9 plus one GET from Tutorial 10.

[Download mock1.zip](../downloads/mock1.zip){: .btn .btn-primary } [See all files](files.md){: .btn }

You get:
- `backend/`: a finished Django REST Framework server. Do not change it, only run it.
- `plant_tracker/`: a Flutter app with numbered `// TODO` comments.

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

On Windows the activate line is `env\Scripts\activate`. `migrate` also adds 5 sample plants.

Check: open http://127.0.0.1:8000/api/v1/plants/ and you should see 5 plants.

Flutter (terminal 2):

```bash
cd plant_tracker
flutter pub get
flutter run -d chrome
```

API:

| Method | URL | What it does |
|---|---|---|
| GET | `/api/v1/plants/` | List of plants |
| GET | `/api/v1/plants/<id>/` | One plant |
| POST | `/api/v1/plants/` | Create a plant (not needed in Mock 1) |

One plant looks like this:

```json
{"id": 1, "name": "Tomato", "category": "Vegetable", "amount": 4, "is_indoor": false, "planted_on": "2026-11-02", "notes": "Needs full sun."}
```

---

## Part A: Home page (15 points)

File: `lib/screens/home_page.dart`, `lib/widgets/item_card.dart`

1. **(5) TODO 1.** Fill `items` with three `MenuItem`s: "My Plants", "Add Plant" and "Logout", each with a fitting icon and a **different** color. Show them in a `GridView.count` with 3 columns below the welcome card.
2. **(10) TODO 2.** In `ItemCard`, use the item's color as the background. When a card is tapped, show a `SnackBar` with the text "You pressed the <name> button!" (for example "You pressed the Logout button!").

## Part B: Add Plant form (35 points)

File: `lib/screens/add_plant_page.dart`

3. **(20) TODO 3.** Add a `GlobalKey<FormState>`, connect it to the `Form`, and replace the placeholder `Text` with these inputs, in this order. Each one stores its value in the matching state variable.

   | Input | Widget | Rule and exact error message |
   |---|---|---|
   | Name | `TextFormField`, label "Name" | Required, not only spaces: "Name cannot be empty." At most 50 characters: "Name must be at most 50 characters." |
   | Amount | `TextFormField`, label "Amount", number keyboard | Must be a whole number: "Enter a whole number." Must be at least 1: "Amount must be at least 1." |
   | Category | `DropdownButtonFormField<String>`, label "Category" | Options from `_categories`, starts at "Vegetable" |
   | Grown indoors | `CheckboxListTile`, title "Grown indoors" | Starts unchecked |
   | Notes | `TextFormField`, label "Notes (optional)", 3 lines | Optional. At most 200 characters: "Notes must be at most 200 characters." |

   The page must not overflow when the keyboard is open.

4. **(15) TODO 4.** When "Save" is pressed, validate the form. If every input is valid, show an `AlertDialog` titled "Plant saved!" that lists each value on its own line, like "Name: Mint", "Amount: 2", "Category: Herb", "Indoor: Yes", "Notes: -" (a dash when empty). An "OK" button closes the dialog (not the page) and resets the form.

## Part C: Navigation (15 points)

Files: `lib/widgets/left_drawer.dart`, `lib/widgets/item_card.dart`, all three screens

5. **(10) TODO 5.** In `LeftDrawer`, add three `ListTile`s: "Home", "Add Plant" and "My Plants". Each one opens its page with `Navigator.pushReplacement`. Add the drawer to all three pages (`HomePage`, `AddPlantPage`, `PlantListPage`).
6. **(5) TODO 6.** On the home page, the "Add Plant" card opens `AddPlantPage` and the "My Plants" card opens `PlantListPage` with `Navigator.push`, so the Back arrow returns to the home page. "Logout" only shows the SnackBar.

## Part D: Plant list from the API (30 points)

Files: `lib/models/plant.dart`, `lib/services/api_service.dart`, `lib/screens/plant_list_page.dart`

7. **(8) TODO 7.** Write `Plant.fromJson` by hand. `planted_on` becomes a `DateTime`, `notes` can be null.
8. **(7) TODO 8.** Write `ApiService.fetchPlants()`: `GET $baseUrl/api/v1/plants/`, throw an `Exception` if the status code is not 200, otherwise return a `List<Plant>`.
9. **(15) TODO 9.** In `PlantListPage`, start the request in `initState` (not in `build`) and show it with a `FutureBuilder`:
   - loading: a `CircularProgressIndicator` in the center,
   - error: the error text and a "Retry" button that runs the request again,
   - empty list: "No plants yet.",
   - data: a `ListView.builder` of `Card`s, each with a `ListTile` showing the name (title), "<category> · planted <YYYY-MM-DD>" (subtitle) and "x<amount>" (trailing).

   Test the error state by stopping the Django server and pressing Retry.

## Part E: Clean up (5 points)

10. **(5)** `flutter analyze` shows "No issues found!" and no `// TODO` comments are left.

---

## Self-check

```bash
flutter test
```

The tests in `test/check_test.dart` check part B and the model. They fail until you finish those parts. They do not check everything, so also click through the app.

When you are done, compare with [the solution](../solutions/mock-1.md).
