# Medicine Tracker 💊

[![CI – Flutter tests](https://github.com/yaroslavaparulia/medicine-tracker/actions/workflows/ci.yml/badge.svg)](https://github.com/yaroslavaparulia/medicine-tracker/actions/workflows/ci.yml)

Flutter-застосунок для нагадувань про прийом ліків, щоденного обліку
самопочуття літньої людини та зв'язку з родичем або опікуном.

## Можливості

- реєстрація, вхід і вибір ролі (літня людина / родич-опікун);
- великий і простий інтерфейс для людей похилого віку;
- нагадування про прийом ліків і підтвердження прийому одним дотиком;
- сповіщення опікуна про пропущений прийом;
- історія прийому та самопочуття з можливістю експорту для лікаря.

## Стек

- Flutter 3.44.4 / Dart 3.12.2;
- Firebase Authentication, Cloud Firestore;
- `flutter_test` для unit- і widget-тестів;
- GitHub Actions для безперервної інтеграції.

## Швидкий старт

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## CI/CD

Workflow [`.github/workflows/ci.yml`](.github/workflows/ci.yml) запускається
на `push` у `main`/`develop`, на `pull_request` до `main` та вручну. Він
встановлює Flutter, виконує `flutter pub get`, `flutter analyze`,
`flutter test --coverage`, перевіряє поріг покриття 60 % і зберігає
`coverage/lcov.info` як artifact.

## Документація

- [Project Portfolio](docs/PROJECT_PORTFOLIO.md) — навігатор по всіх ЛР №1–9;
- [ЛР №7: метрики та рефакторинг](docs/lab7/README.md);
- [ЛР №8: тест-план і тести](docs/lab8/README.md);
- [ЛР №9: CI/CD і захист проєкту](docs/lab9/README.md);
- [Тест-план](docs/test_plan.docx), [звіт ЛР №8](docs/lab8/), [звіт ЛР №9](docs/lab9/).

## Структура

```text
lib/            код застосунку (features/auth, features/home, widgets)
test/           unit- і widget-тести
docs/           документація, звіти, тест-план, діаграми
.github/        CI workflow та допоміжні скрипти
```
