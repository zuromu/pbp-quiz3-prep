---
title: Quiz-day tips
nav_order: 6
---

# Quiz-day tips


## Before the quiz
- Be in the lab by 13:50. KKI must take session 1 (14:00 to 15:40).
- Phone and watch off, in your bag at the front.
- Remember: only VS Code, SCELE slides, Django docs, localhost:8000 and W3Schools are allowed (unless the TA says more for Quiz 3). No notes, not this site.

## First 5 minutes (do these before writing any code)
1. Download the template from SCELE and unzip it to a short path, like `C:\quiz3` or the Desktop. Long paths with spaces can break Flutter.
2. Open the **whole folder** in VS Code (File, Open Folder).
3. Terminal 1, backend: `cd backend`, make the venv, activate it, `pip install -r requirements.txt`, `python manage.py migrate`, `python manage.py runserver`. Open the API URL in the browser and check you see JSON.
4. Terminal 2, Flutter: `cd` into the Flutter folder, `flutter pub get`, `flutter run -d chrome`. Wait until the starter app shows.
5. Now both run. If something fails here, fix it first (see the [Debug list](04-debug-list.md)) or ask the TA right away. Setup problems are not your fault, but time lost is.

## Reading the soal
1. Read the **whole** soal once before coding. Five minutes of reading saves twenty of rework.
2. Write down the points per part. Do the cheap, high-point parts first.
3. Search for every TODO in the code: `Ctrl+Shift+F` and type `TODO`. Number them in the order the soal gives.
4. Note exact names the soal asks for: class names, file names, labels, error messages, routes. Graders often check exact text.
5. Note the field names in the JSON (open the API in the browser). Copy them exactly into `fromJson`.

## While coding
- One TODO at a time. After each one, save and hot restart (`R`). If it works, move on.
- Stuck more than 10 minutes on one part? Leave a working simpler version and go to the next part. Come back at the end.
- Keep the app running. A red screen right before the deadline is the worst case.
- Do not rename files or classes the soal gave you.
- Do not add packages (the lab may have no internet for `pub get`).

## Last 15 minutes
1. Stop adding features.
2. Run `flutter analyze` in the Flutter folder. Fix errors (red). Warnings are less important but fix them if quick.
3. Hot restart and click through every part of the soal once: open each page, submit a form with an empty field and with good data, check the list loads.
4. Remove leftover `// TODO` comments if the soal says so (Tutorial 9 asked for none at submit).
5. Do not leave `print` spam or broken code commented in a way that breaks the build.

## Submitting
1. Read the soal's submit instructions. Usually: zip the project folder and upload to SCELE.
2. Before zipping, delete heavy folders the soal does not want: Flutter `build/` and `.dart_tool/`, Django `env/` (your venv). Ask the TA if unsure. A huge zip can fail to upload.
3. Name the zip the way the soal says (often `NPM_Name.zip`).
4. Upload, then **open the SCELE submission page again** and check the file is there with the right name and size. Click "Submit" / "Save changes" if there is a button.
5. Submit at least 5 minutes before the end. SCELE gets slow at the deadline.
