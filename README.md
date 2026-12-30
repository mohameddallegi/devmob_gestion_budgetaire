# DEVMOB – Budget Management and Expense Tracking

A Flutter mobile app to track income and expenses, organize them by category, follow a real-time balance, set monthly budget goals and read charts of where the money goes.

Course project 9, **DEVMOB – GestionBudgetaire**.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/01-login.png" width="200"><br><sub>Login</sub></td>
    <td align="center"><img src="screenshots/02-home.png" width="200"><br><sub>Home and balance</sub></td>
    <td align="center"><img src="screenshots/03-add-transaction.png" width="200"><br><sub>Add a transaction</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/04-categories.png" width="200"><br><sub>Categories</sub></td>
    <td align="center"><img src="screenshots/05-reports.png" width="200"><br><sub>Reports and charts</sub></td>
    <td align="center"><img src="screenshots/06-budget-goals.png" width="200"><br><sub>Monthly budget goals</sub></td>
  </tr>
</table>

## Features

**Accounts**
- Sign up, log in, log out and reset a password (local accounts, each user only sees their own data).
- The session is kept between launches, so you stay logged in after closing the app.
- Edit your profile and change your password.

**Transactions**
- Add income and expenses with amount, date, category, optional description and payment method.
- Edit and delete a transaction, open a details screen, search by text and filter by income or expenses.
- The balance, income and expense totals update immediately after every change.

**Categories**
- Default categories (Food, Transport, Bills, Shopping, Health, Salary, Refund).
- Create your own income or expense categories and pick an icon.

**Monthly budget goals**
- Set a spending limit per category and per month, for example "no more than 150 DT on Food".
- The progress bar is blue under 80% of the limit, orange from 80% and red above 100%.
- Adding an expense that brings a goal close to, or over, its limit shows a warning.

**Reports**
- Month selector with total income and expenses for the month.
- Donut chart of expenses (or income) by category, plus a table with amount and share.
- Bar chart of the balance at the end of each of the last 6 months.

**Settings**
- Currency (Tunisian Dinar), security, and Backup, which copies all transactions as CSV to the clipboard.

## Tech stack

| Purpose | Choice |
|---|---|
| Framework | Flutter (Dart) |
| State management | `provider` |
| Local database | SQLite through `sqflite` |
| Charts | `fl_chart` |
| Encrypted storage | `flutter_secure_storage` (session) |
| Password hashing | `crypto` (salted SHA-256) |
| Formatting | `intl` |

## Architecture

The code is split in layers, and each layer only talks to the one below it:

```
Screen (views/)  ->  Provider  ->  Service  ->  Repository  ->  SQLite
what you see        holds state    business     saves data       (or memory
                    and notifies   logic                         in Chrome)
```

```
lib/
├── models/       User, Category, Transaction, BudgetGoal, TxType
├── services/     AuthService, BudgetService, TransactionService, ChartService,
│                 repository interface, SQLite and in-memory repositories, PasswordHasher
├── providers/    AuthProvider, BudgetProvider, TransactionProvider
├── views/
│   ├── auth/         Welcome, Login, Register, Forgot password, AuthGate
│   ├── dashboard/    OverviewPage, BalanceCard, RecentTransactions, MainShell
│   ├── transaction/  AddTransactionPage, TransactionListPage, TransactionDetailPage
│   ├── category/     CategoryPage, CreateCategoryPage
│   ├── report/       ReportPage, ChartView
│   └── settings/     ProfilePage, EditProfilePage, SettingsPage, ChangePasswordPage,
│                     BudgetGoalPage, AddBudgetGoalPage
├── widgets/      TransactionTile, CategoryCard, PieChartWidget, BarChartWidget, shared widgets
├── utils/        formatters, validators, category icons, CSV export
├── theme.dart    colors and input style taken from the Figma mockup
└── main.dart
```

Why it is built this way:

- **Repository interface.** The app only depends on `BudgetRepository`. SQLite implements it on phones, and an in-memory version implements it for the browser, so the same screens work on both. Moving to Firebase later would mean writing one new class.
- **Pure business logic.** Balance, category totals and goal progress are `static` functions in `BudgetService` and `ChartService`. They take lists and return numbers, with no database or UI, which makes them easy to unit test.
- **Provider.** A provider calls `notifyListeners()` after each change, and every screen that watches it rebuilds. That is why the balance is always up to date.

### Database

| Table | Main columns |
|---|---|
| `users` | id, name, email (unique), phone, password_hash, salt |
| `categories` | id, user_id, name, type (income/expense), icon |
| `transactions` | id, user_id, category_id, amount, type, date, description, payment |
| `budget_goals` | id, user_id, category_id, month (`yyyy-MM`), limit_amount, unique per (user, category, month) |

Foreign keys are enabled, and every query is filtered by `user_id`.

### Security

- Passwords are never stored. Only a salted SHA-256 hash and the salt are saved.
- The logged-in user id is kept in `flutter_secure_storage` (Android Keystore / iOS Keychain).
- Data never leaves the device.

## Tests

```bash
flutter test
```

31 tests cover:

- **Balance calculation** (income minus expenses, empty list, negative balance, month filtering).
- **Budget limits** (only the right category and month count, warning from 80%, exceeded only above the limit).
- **Totals by category** and the data behind the charts (slices add up to 100%, running monthly balance, year wrap-around).
- **Password hashing** and the model-to-database conversions.
- A **widget test** for the balance card.

## Getting started

Requirements: Flutter 3.33 or newer (developed with 3.47) and an Android emulator or device. On Windows, enable Developer Mode (Settings, then For developers) so Flutter can build plugins.

```bash
git clone https://github.com/mohameddallegi/devmob_gestion_budgetaire.git
cd devmob_gestion_budgetaire
flutter pub get

flutter run                # Android emulator or phone (real SQLite database)
flutter run -d chrome      # quick UI preview (data is kept in memory only)
flutter test               # run the tests
flutter build apk --release
```

The release APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Design decisions and limitations

- **Local accounts.** Authentication is local (SQLite plus hashed passwords) and not Firebase or Supabase. It works offline, but there is no sync between devices.
- **Password reset is local.** It lets the person holding the device choose a new password for an account stored on it, which is acceptable for an offline app and would need an email flow with a server.
- **The database file is not encrypted.** Passwords are hashed and the session is in encrypted storage, but encrypting the whole database (for example with SQLCipher) is a possible next step.
- **Chrome is a preview only.** The `sqflite` package does not run on the web, so the browser build keeps data in memory and loses it on refresh.

Possible improvements: Firebase sync, editing and deleting categories, budget alerts as notifications, and French and Arabic translations.

## Demo and design

- **Android APK:** download `app-release.apk` from the [latest release](https://github.com/mohameddallegi/devmob_gestion_budgetaire/releases/latest).
- **Figma mockup (17 screens):** [open in Figma](https://www.figma.com/design/ozXJ3fo9VxqKppdA8D8FrY/projetflutter)
## Author

[@mohameddallegi](https://github.com/mohameddallegi)
