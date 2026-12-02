---
title: Home
nav_order: 1
permalink: /
---

# PBP Programming Quiz 3 prep
{: .fs-9 }

Flutter forms, layouts and navigation, plus calling a Django REST Framework backend. Two timed mock quizzes with starter code, a backend that runs, and full solutions.
{: .fs-5 .fw-300 }

[Start with the study plan](01-study-plan.md){: .btn .btn-primary .fs-5 .mr-2 }
[Open Mock 1](mock1/SOAL.md){: .btn .fs-5 }

---

**Quiz 3:** Wednesday 2 December 2026, 14:00 WIB, 90 minutes. Computer lab, Safe Exam Browser, VS Code. You get a template project (a ready DRF backend plus a Flutter app) and a soal with TODOs, then submit on SCELE.

{: .warning }
> The official quiz rules (the "Peraturan dan Ketentuan Kuis Pemrograman" page on SCELE) allow only: **VS Code, the course slides on SCELE, the official Django docs, a browser for localhost:8000, and W3Schools.**
> Flutter docs, pub.dev, the tutorial site and quicktype are **not** on that list, and opening anything else counts as cheating. Ask the TA whether Quiz 3 allows more. Until then, plan to work from memory, which means the [cheat-sheet](03-cheat-sheet.md) matters most.
> This site is personal notes, so it is **not** allowed during the quiz either.

## What is here

| Page | Use it for |
|---|---|
| [Study plan](01-study-plan.md) | What to do tonight and in a 1 hour morning review |
| [Docs map](02-docs-map.md) | Where to click in the docs for each topic (only if allowed) |
| [Cheat-sheet](03-cheat-sheet.md) | Every snippet to memorize, from running Django to FutureBuilder |
| [Debug list](04-debug-list.md) | CORS, 10.0.2.2, ALLOWED_HOSTS, overflow, setState errors and more |
| [Quiz-day tips](05-quiz-day-tips.md) | The first 5 minutes, reading the soal, submitting |

## Mock quizzes

| Mock | Time | Covers | Problem sheet | Code | Download | Solution |
|---|---|---|---|---|---|---|
| 1. Plant Tracker | 60 min | GridView, SnackBar, form + validators, drawer, push / pushReplacement, GET + FutureBuilder | [Soal](mock1/SOAL.md) | [Files](mock1/files.md) | [mock1.zip](downloads/mock1.zip) | [Solution](solutions/mock-1.md) |
| 2. Workshop Hub | 90 min | Everything in Mock 1 plus date picker, switch, filters, token login with provider, POST, DELETE, detail page | [Soal](mock2/SOAL.md) | [Files](mock2/files.md) | [mock2.zip](downloads/mock2.zip) | [Solution](solutions/mock-2.md) |

Each zip has the soal, the `backend/` folder and the Flutter starter. Unzip it, follow the setup at the top of the soal, set a timer, and only open the solution afterwards.

## Order of priority

The rules describe Quiz 3 as "Flutter fundamentals through Flutter Forms, Layouts, and Navigation", which is Tutorials 8 and 9 plus Assignments 7 and 8. The template comes with a DRF backend, so Tutorial 10 integration is covered too, after the core.

| Rank | Topic | Taught in |
|---|---|---|
| 1 | Form, TextFormField, validators, dropdown, date picker, AlertDialog | Tutorial 9, Assignment 8 |
| 2 | Navigator push / pop / pushReplacement, Drawer | Tutorial 9 |
| 3 | Column, Row, Padding, Card, GridView, SnackBar, Stateless vs Stateful | Tutorial 8, Assignment 7 |
| 4 | http GET, model fromJson, FutureBuilder with loading / error / empty | Tutorial 10 |
| 5 | POST with a token header, provider, login | Tutorial 10, Assignment 9 |
| 6 | Running the DRF backend | Tutorial 7 |
