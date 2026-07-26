# FinTrack — Premium Expense Tracker

A modern, fintech-style Flutter expense tracker for **Android** and **iOS** with clean architecture, Riverpod state management, and Hive local storage.

## Features

- **Dashboard** — Total balance, income/expenses/savings, budget overview, insights, recent transactions
- **Transactions** — Add income/expense/transfer, categories, search & filters
- **Calendar** — Day-by-day expense tracking with monthly overview
- **Statistics** — Pie, bar, and line charts with weekly/monthly/yearly views
- **Summary** — Full financial report with accounts and category breakdown
- **Monthly** — Month-over-month comparison and trends
- **Accounts** — Cash, Mobile Money, Bank, Savings, custom accounts
- **Budget** — Monthly and category budgets with alerts
- **Transfers** — Move money between accounts with history
- **Export** — CSV, PDF, Excel (daily/weekly/monthly/custom range)
- **Settings** — Dark/light theme, currency, backup, notifications, biometrics
- **Auth** — Email, Google Sign-In, biometric login (optional)

## Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.x (stable) |
| Architecture | Clean Architecture + feature folders |
| State | Riverpod |
| Database | Hive |
| Navigation | go_router |
| Charts | fl_chart |
| Export | csv, pdf, excel |

## Project Structure

```
lib/
├── core/           # Theme, widgets, services, utils, router
├── domain/         # Models, enums
├── data/           # Repositories, seed data
├── providers/      # Riverpod providers
└── features/       # Feature screens (MVVM-style presentation)
    ├── dashboard/
    ├── transactions/
    ├── calendar/
    ├── statistics/
    ├── accounts/
    ├── budget/
    ├── transfer/
    ├── export/
    ├── settings/
    └── ...
```

## Getting Started

### Prerequisites

- Flutter SDK (3.11+)
- Android Studio / Xcode for device builds

### Install & Run

```bash
cd expense_tracker2
flutter pub get
flutter run
```

### Build Release

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## Mock Data

On first launch, the app seeds sample accounts, transactions, budgets, and transfers so you can explore all screens immediately.

## Configuration

- **Google Sign-In**: Add your OAuth client IDs in `android/app/google-services.json` and iOS `Info.plist` for production use.
- **Notifications**: Android 13+ may require notification permission at runtime.

## License

MIT — Free for personal and commercial use.
