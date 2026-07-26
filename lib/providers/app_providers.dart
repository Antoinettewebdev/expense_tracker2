import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/services/auth_service.dart';
import '../core/services/export_service.dart';
import '../core/services/notification_service.dart';
import '../core/utils/financial_analytics.dart';
import '../data/repositories/account_repository.dart';
import '../data/repositories/budget_repository.dart';
import '../data/repositories/transaction_repository.dart';
import '../data/repositories/transfer_repository.dart';
import '../domain/models/account_model.dart';
import '../domain/models/budget_model.dart';
import '../domain/enums/transaction_type.dart';
import '../domain/models/transaction_model.dart';
import '../domain/models/transfer_model.dart';

// Repositories
final transactionRepoProvider = Provider((ref) => TransactionRepository());
final accountRepoProvider = Provider((ref) => AccountRepository());
final budgetRepoProvider = Provider((ref) => BudgetRepository());
final transferRepoProvider = Provider((ref) => TransferRepository());
final authServiceProvider = Provider((ref) => AuthService());
final exportServiceProvider = Provider((ref) => ExportService());
final notificationServiceProvider = Provider((ref) => NotificationService());

// Settings
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(AppConstants.prefsThemeMode) ?? 0;
    state = ThemeMode.values[index.clamp(0, 2)];
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefsThemeMode, mode.index);
  }
}

final currencyProvider = StateNotifierProvider<CurrencyNotifier, String>((ref) {
  return CurrencyNotifier();
});

class CurrencyNotifier extends StateNotifier<String> {
  CurrencyNotifier() : super('USD') {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(AppConstants.prefsCurrency) ?? 'USD';
  }

  Future<void> setCurrency(String currency) async {
    state = currency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefsCurrency, currency);
  }
}

final onboardingProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(AppConstants.prefsOnboardingDone) ?? false;
});

final biometricEnabledProvider = StateProvider<bool>((ref) => false);

// Data providers
final transactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  return ref.watch(transactionRepoProvider).getAll();
});

final accountsProvider = FutureProvider<List<AccountModel>>((ref) async {
  return ref.watch(accountRepoProvider).getAll();
});

final transfersProvider = FutureProvider<List<TransferModel>>((ref) async {
  return ref.watch(transferRepoProvider).getAll();
});

final currentBudgetProvider = FutureProvider<BudgetModel?>((ref) async {
  final now = DateTime.now();
  return ref.watch(budgetRepoProvider).getForMonth(now.month, now.year);
});

final financialSummaryProvider = Provider<FinancialSummary>((ref) {
  final txs = ref.watch(transactionsProvider).valueOrNull ?? [];
  return FinancialAnalytics.summary(txs, month: DateTime.now());
});

final totalBalanceProvider = Provider<double>((ref) {
  final accounts = ref.watch(accountsProvider).valueOrNull ?? [];
  return accounts.fold(0.0, (sum, a) => sum + a.balance);
});

// Search & filter state
class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.categoryId,
    this.type,
    this.start,
    this.end,
  });

  final String query;
  final String? categoryId;
  final TransactionType? type;
  final DateTime? start;
  final DateTime? end;

  TransactionFilter copyWith({
    String? query,
    String? categoryId,
    TransactionType? type,
    DateTime? start,
    DateTime? end,
    bool clearCategory = false,
    bool clearType = false,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      type: clearType ? null : (type ?? this.type),
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }
}

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) => const TransactionFilter());

final filteredTransactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final filter = ref.watch(transactionFilterProvider);
  return ref.watch(transactionRepoProvider).search(
        query: filter.query.isEmpty ? null : filter.query,
        categoryId: filter.categoryId,
        type: filter.type,
        start: filter.start,
        end: filter.end,
      );
});

void refreshAllData(WidgetRef ref) {
  ref.invalidate(transactionsProvider);
  ref.invalidate(accountsProvider);
  ref.invalidate(transfersProvider);
  ref.invalidate(currentBudgetProvider);
  ref.invalidate(filteredTransactionsProvider);
}
