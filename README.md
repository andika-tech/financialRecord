# Financial Record

Offline-first personal finance tracker built with **Flutter** and **Riverpod**.
Its main idea is **pay-cycle budgeting**: a "month" runs from your payday
(for example the 25th to the 24th) instead of the 1st to the end of the calendar month.

![CI](https://github.com/andika-tech/financialRecord/actions/workflows/ci.yml/badge.svg)

## Features

- Add, edit, and delete income and expense transactions, grouped by category
- Total balance and per-cycle summary, with navigation between pay cycles
- Category breakdown chart for expenses and income
- Category budgets with safe, warning (80%+), and over-budget indicators
- Recurring transactions (salary, installments, subscriptions) recorded automatically when due
- CSV export, safe against spreadsheet formula injection and Excel-friendly
- Local SQLite storage, works fully offline
- Rupiah formatting, light and dark theme following the system setting

## Tech stack

Flutter, Dart, Riverpod, sqflite, shared_preferences, fl_chart, share_plus, intl.

## Architecture

```
lib/
├── core/          theme, category constants, formatting utilities
├── domain/        entities and pure business logic (no Flutter or database)
├── data/          SQLite database, mappers, repository implementation
└── presentation/  Riverpod providers, pages, widgets, actions
```

Business rules live in `domain/logic` and are covered by unit tests:
`PayCycle`, `BalanceCalculator`, `BudgetCalculator`, `RecurringGenerator`, and `CsvExporter`.

## Getting started

```bash
flutter pub get
flutter run
flutter test
```

A ready-to-install APK is available on the
[Releases](https://github.com/andika-tech/financialRecord/releases) page.

## Implementation notes

- Pay cycles handle short months: a payday on the 31st falls on the last day of shorter months.
- Recurring transactions are generated when the app opens and catch up on missed months without creating duplicates.
- CSV export uses a semicolon delimiter and a UTF-8 BOM so it opens correctly in Excel with Indonesian regional settings.

## Limitations and roadmap

- Recurring transactions are processed on app launch, not by background tasks or notifications.
- No cloud sync or multi-device support yet.
- The app interface is currently in Indonesian; English localization is planned.
- Release APKs are signed with the debug key, which is fine for demos but not for store distribution.

## License

MIT