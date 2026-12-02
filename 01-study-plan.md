---
title: Study plan
nav_order: 2
---

# Study plan


The quiz is today at 14:00. You are in session 1 (KKI must take it), so be seated by 13:50. Sleep matters more than one extra hour of study. Stop by 03:30 at the latest.

## Tonight (about 3 to 3.5 hours)

### Block 1: setup and the backend (20 min)
1. Read the warning at the top of the [home page](index.md). Open SCELE and find the Flutter slides (weeks 10 to 13). Slides are allowed in the quiz, so learn where they are now.
2. Download [mock1.zip](downloads/mock1.zip), unzip it, open `backend` and run it with the steps in [Cheat-sheet part 1](03-cheat-sheet.md#1-run-the-drf-backend-fast). Do it from memory the second time.
3. Open `http://127.0.0.1:8000/api/v1/plants/` in the browser. You should see JSON.

### Block 2: forms (45 min), the most likely topic
1. Read [Cheat-sheet part 3](03-cheat-sheet.md#3-form-textformfield-validators) and part 4 out loud once.
2. Close the cheat-sheet. In an empty Flutter project, type from memory: a StatefulWidget page with a `Form`, `GlobalKey<FormState>`, two `TextFormField`s with validators, a `DropdownButtonFormField`, a `CheckboxListTile`, a date picker field, a Save button that validates and opens an `AlertDialog` showing the values.
3. Compare with the cheat-sheet. Write down every line you got wrong, then type it again.

### Block 3: navigation and drawer (25 min)
1. Add a `LeftDrawer` to the project from block 2 with Home and Add entries.
2. Home uses `pushReplacement`, a card button uses `push`, the dialog OK uses `pop`.
3. Say out loud the difference between push, pushReplacement and pop. This is also a common reflective question.

### Block 4: Mock 1 (60 min, timed)
1. Set a 60 minute timer. Do [Mock 1](mock1/SOAL.md) like the real quiz.
2. Mark what you could not finish. Check [the solution](solutions/mock-1.md) only after the timer ends.

### Block 5: integration (30 min)
1. Read [Cheat-sheet parts 8 to 10](03-cheat-sheet.md#8-model-with-fromjson-and-tojson) (model, http, FutureBuilder).
2. Write the `fromJson` by hand for the Mock 2 model without looking.
3. Read the [Debug list](04-debug-list.md) once, especially CORS, 10.0.2.2 and ALLOWED_HOSTS.

### Block 6 (only if you still have energy): start Mock 2 (up to 45 min)
Do parts A to C of [Mock 2](mock2/SOAL.md). Finish it in the morning if there is time. If you are tired, skip this and sleep.

## Morning (1 hour, before you leave)

1. (15 min) From memory on paper or in VS Code: Form + validators, Drawer, push/pop/pushReplacement, FutureBuilder with 3 states. Check against the cheat-sheet.
2. (20 min) Redo the parts of Mock 1 or Mock 2 you got wrong last night. Only those.
3. (10 min) Run the backend from scratch once more: venv, install, migrate, runserver. Note the Windows activate command, the lab PCs are probably Windows.
4. (10 min) Read [Quiz-day tips](05-quiz-day-tips.md) and the top 5 of the [Debug list](04-debug-list.md).
5. (5 min) Eat. Leave early.

## What to skip if time runs out
- json_serializable and build_runner (write `fromJson` by hand instead, it needs no internet).
- CookieRequest / pbp_django_auth (not taught this year).
- ViewSets and routers (the course used `@api_view`, and the backend is given anyway).
- CI/CD and GitHub Actions.
