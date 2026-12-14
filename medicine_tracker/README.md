# Medicine Tracker 💊

[![CI – Flutter tests](https://github.com/yaroslavaparulia/medicine-tracker/actions/workflows/ci.yml/badge.svg)](https://github.com/yaroslavaparulia/medicine-tracker/actions/workflows/ci.yml)

Flutter-застосунок для нагадувань про прийом ліків, щоденного обліку
самопочуття літньої людини та зв'язку з родичем або опікуном.

## Можливості

- реєстрація, вхід і вибір ролі (літня людина / родич-опікун);
- великий і простий інтерфейс для людей похилого віку;
- препарати з розкладом на день, тиждень і паузою прийому;
- нагадування про прийом, статуси «Час прийняти / Пропущено / Прийнято»;
- підтвердження прийому одним дотиком, відкладання на 10 хвилин;
- родинний доступ за шестизначним кодом, який можна скопіювати й передати;
  код, створений на телефоні пацієнта, діє на іншому пристрої опікуна;
- картка пропущених прийомів для пацієнта та опікуна;
- нагадування від опікуна, яке пацієнт бачить у застосунку;
- щоденний запис самопочуття за шкалою 1–5 із нотаткою;
- історія за 7 днів і PDF-звіт для лікаря;
- масштаб тексту 100 / 115 / 130 % і високий контраст;
- локальне офлайн-зберігання даних на пристрої.

## Стек

- Flutter 3.44.4 / Dart 3.12.2;
- Firebase Authentication (вхід), Cloud Firestore (обмін кодами запрошення)
  + `shared_preferences` (локальні дані);
- `pdf` і `printing` для звіту з кирилицею;
- `flutter_test` для unit- і widget-тестів;
- GitHub Actions для безперервної інтеграції.

## Швидкий старт

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Демо без Firebase (одразу головний екран і приклади ліків):

```powershell
flutter run -d chrome -t lib/main_demo.dart
flutter run -d chrome -t lib/main_demo.dart --dart-define=DEMO_ROLE=caregiver
```

Демо-дані зберігаються локально між запусками. Повний сценарій
підключення опікуна можна пройти на одному пристрої:

1. у ролі пацієнта відкрити «Родинний доступ» і створити код;
2. натиснути іконку зміни ролі у верхньому меню (демо-режим);
3. у ролі опікуна відкрити «Підключитися за кодом» і ввести цей код.

Стартовий код демо-даних — `123456`, але код, створений пацієнтом,
теж працює. У демо-режимі коди діють у межах одного пристрою.

У звичайному режимі (вхід через Firebase) коди публікуються в Cloud
Firestore, тому пацієнт і опікун можуть бути на різних пристроях.
Правила безпеки для колекції `invites` лежать у `firestore.rules` і
розгортаються командою `firebase deploy --only firestore:rules`.
На Windows/Linux без плагіна Firebase застосунок автоматично
запускається з демо-автентифікацією.

## CI/CD

Workflow [`.github/workflows/ci.yml`](.github/workflows/ci.yml) запускається
на `push` у `main`/`develop`, на `pull_request` до `main` та вручну. Він
встановлює Flutter, виконує `flutter pub get`, `flutter analyze`,
`flutter test --coverage`, перевіряє поріг покриття 60 % і зберігає
`coverage/lcov.info` як artifact.

## Документація

- [MVP: що працює та як запустити](docs/MVP.md);
- [Project Portfolio](docs/PROJECT_PORTFOLIO.md) — навігатор по всіх ЛР №1–9;
- [ЛР №7: метрики та рефакторинг](docs/lab7/README.md);
- [ЛР №8: тест-план і тести](docs/lab8/README.md);
- [ЛР №9: CI/CD і захист проєкту](docs/lab9/README.md);
- [Тест-план](docs/test_plan.docx), [звіт ЛР №8](docs/lab8/), [звіт ЛР №9](docs/lab9/).

## Структура

```text
lib/
  core/         налаштування доступності, розміри, формат дат, навігація
  features/     auth, medicines, wellbeing, family, history, health, home, settings
  widgets/      спільні віджети
test/           unit- і widget-тести
docs/           документація, звіти, тест-план, діаграми
.github/        CI workflow та допоміжні скрипти
```
