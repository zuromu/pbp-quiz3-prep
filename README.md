# PBP Programming Quiz 3 prep

Quiz 3: Wednesday 2 December 2026, 14:00 WIB, 90 minutes, computer lab, Safe Exam Browser, VS Code.

> **Check this first.** The official quiz rules (the "Peraturan dan Ketentuan Kuis Pemrograman" page on SCELE) list only these as allowed:
> VS Code, the course slides on SCELE, the official Django documentation, a browser for localhost:8000, and W3Schools.
> Flutter docs, pub.dev, the tutorial site and quicktype are **not** on that list. The same page says opening anything else counts as cheating.
> Ask the TA or check the SCELE announcement for Quiz 3 before you count on the docs map. Plan as if you only have the slides and your memory. That is why the cheat-sheet matters most.
> This site is personal notes, so it is **not** allowed during the quiz.

The rules describe Quiz 3 as "Flutter fundamentals through Flutter Forms, Layouts, and Navigation". That is Tutorials 8 and 9 plus Assignments 7 and 8. Tutorial 10 (backend integration) may still show up because the template comes with a DRF backend, so it is covered too, just after the core.

## Pages

1. [Study plan](01-study-plan.md): what to do tonight and in the morning
2. [Docs map](02-docs-map.md): where to click for each topic (if allowed)
3. [Cheat-sheet](03-cheat-sheet.md): the snippets to memorize
4. [Debug list](04-debug-list.md): common errors and fast fixes
5. [Quiz-day tips](05-quiz-day-tips.md): first 5 minutes, reading the soal, submitting

## Mock quizzes

- [Mock 1 (easier, about 60 min)](mock1/SOAL.md): form, drawer, navigation, list from the API
- Mock 2 (harder, 90 min), not finished yet, backend only in `mock2/backend`: adds a detail page, POST with a token login, filters and a delete

Try each mock first. The answers are in [solutions/](solutions/README.md).

## Order of priority

| Rank | Topic | Source |
|---|---|---|
| 1 | Form, TextFormField, validators, dropdown, date picker, AlertDialog | Tutorial 9, Assignment 8 |
| 2 | Navigator push / pop / pushReplacement, Drawer | Tutorial 9 |
| 3 | Column, Row, Padding, Card, GridView, SnackBar, Stateless vs Stateful | Tutorial 8, Assignment 7 |
| 4 | http GET, model fromJson, FutureBuilder with loading / error / empty | Tutorial 10 |
| 5 | POST with a token header, provider, login | Tutorial 10, Assignment 9 |
| 6 | Running the DRF backend | Tutorial 7 |
