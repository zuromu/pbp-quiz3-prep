# Mock 1 solution: Plant Tracker

Try [Mock 1](../mock1/SOAL.md) first. This page explains each part, then shows all the code.

[Download all solutions (zip)](../downloads/solutions.zip){: .btn .btn-primary }

Checked on Flutter 3.47.9: `flutter analyze` says "No issues found!", `flutter test` passes 2 tests, and `ApiService.fetchPlants()` reads all 5 plants from the running backend.

## How each part works

**Part A (home).** `items` is a `static const` list of `MenuItem(name, icon, color)`. `GridView.count(crossAxisCount: 3)` sits inside a `Column`, so it needs `shrinkWrap: true` and `primary: false`, or Flutter complains about unbounded height. `ItemCard` uses `Material(color: item.color)` with an `InkWell` for the tap ripple. The SnackBar uses `..hideCurrentSnackBar()..showSnackBar(...)` so quick taps do not queue up.

**Part B (form).** A `GlobalKey<FormState>` goes on the `Form`. Each `TextFormField` saves its value in `onChanged` and checks it in `validator`, which returns the error text or `null`. The amount uses `int.tryParse`, which gives `null` for "abc", so one check covers "not a number". The dropdown and checkbox are not validated, they always have a value. `SingleChildScrollView` stops the overflow when the keyboard opens.

**Dialog.** `showDialog` gets its own `builder` context. `Navigator.pop(context)` with **that** context closes only the dialog. The OK button also calls `reset()` and puts the dropdown and checkbox back with `setState`, because `reset()` only resets fields that have an `initialValue`.

**Part C (navigation).** Drawer items use `pushReplacement`, so opening pages from the drawer does not stack them up. Home cards use `push`, so the Back arrow returns home. That difference is the usual reflective question.

**Part D (API).** `fromJson` is a `factory` constructor. `DateTime.parse` reads `"2026-11-02"`, and `notes` is `String?` because Django sends `null`. The Future is made once in `initState`. Making it in `build` would send a new request on every rebuild. Retry calls `setState` with a new Future, so the `FutureBuilder` shows the spinner again.
