---
title: Mock quizzes
nav_order: 7
has_children: true
---

# Mock quizzes

Each mock is written like a real problem sheet, with points per part. Do it timed, from memory, with the backend running.

| Mock | Time | Problem sheet | All files on one page | Download |
|---|---|---|---|---|
| 1. Plant Tracker (easier) | 60 min | [Soal](mock1/SOAL.md) | [Files](mock1/files.md) | [mock1.zip](downloads/mock1.zip) |
| 2. Workshop Hub (harder) | 90 min | [Soal](mock2/SOAL.md) | [Files](mock2/files.md) | [mock2.zip](downloads/mock2.zip) |

## How to use a mock

1. Download the zip and unzip it somewhere with a short path.
2. Terminal 1: run the backend (the steps are at the top of the soal).
3. Terminal 2: `cd` into the Flutter folder, then `flutter pub get` and `flutter run -d chrome`.
4. Set a timer and work through the TODOs in the order of the soal.
5. Run `flutter test` to self-check, then `flutter analyze`.
6. Compare with the [solutions](solutions/index.md).

{: .note }
The starters compile and run as they are, so you can see each part change as you finish it. The tests in `test/check_test.dart` fail until you do the parts they check. That is expected.
