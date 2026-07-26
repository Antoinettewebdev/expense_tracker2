import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/accounts/presentation/accounts_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/budget/presentation/budget_screen.dart';
import '../../features/export/presentation/export_screen.dart';
import '../../features/monthly/presentation/monthly_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/main_shell.dart';
import '../../features/summary/presentation/summary_screen.dart';
import '../../features/transactions/presentation/add_transaction_screen.dart';
import '../../features/transfer/presentation/transfer_screen.dart';

class AppRouter {
  static final _rootKey = GlobalKey<NavigatorState>();

  static GoRouter create({required bool onboardingDone}) {
    return GoRouter(
      navigatorKey: _rootKey,
      initialLocation: onboardingDone ? '/' : '/onboarding',
      routes: [
        GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
        GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
        GoRoute(path: '/', builder: (_, __) => const MainShell()),
        GoRoute(path: '/add', builder: (_, __) => const AddTransactionScreen()),
        GoRoute(
          path: '/edit/:id',
          builder: (_, state) => AddTransactionScreen(
            transactionId: state.pathParameters['id'],
          ),
        ),
        GoRoute(path: '/summary', builder: (_, __) => const SummaryScreen()),
        GoRoute(path: '/monthly', builder: (_, __) => const MonthlyScreen()),
        GoRoute(path: '/accounts', builder: (_, __) => const AccountsScreen()),
        GoRoute(path: '/budget', builder: (_, __) => const BudgetScreen()),
        GoRoute(path: '/transfer', builder: (_, __) => const TransferScreen()),
        GoRoute(path: '/export', builder: (_, __) => const ExportScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      ],
    );
  }
}
