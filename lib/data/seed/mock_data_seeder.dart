import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/category_constants.dart';
import '../../domain/enums/account_type.dart';
import '../../domain/enums/transaction_type.dart';
import '../../domain/models/account_model.dart';
import '../../domain/models/budget_model.dart';
import '../../domain/models/transaction_model.dart';
import '../../domain/models/transfer_model.dart';
import '../repositories/account_repository.dart';
import '../repositories/budget_repository.dart';
import '../repositories/transaction_repository.dart';
import '../repositories/transfer_repository.dart';

class MockDataSeeder {
  MockDataSeeder({
    AccountRepository? accountRepo,
    TransactionRepository? transactionRepo,
    BudgetRepository? budgetRepo,
    TransferRepository? transferRepo,
  })  : _accounts = accountRepo ?? AccountRepository(),
        _transactions = transactionRepo ?? TransactionRepository(),
        _budgets = budgetRepo ?? BudgetRepository(),
        _transfers = transferRepo ?? TransferRepository();

  final AccountRepository _accounts;
  final TransactionRepository _transactions;
  final BudgetRepository _budgets;
  final TransferRepository _transfers;
  final _uuid = const Uuid();

  Future<void> seedIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(AppConstants.prefsDataSeeded) == true) return;

    final cashId = _uuid.v4();
    final bankId = _uuid.v4();
    final mobileId = _uuid.v4();
    final savingsId = _uuid.v4();

    final accounts = [
      AccountModel(id: cashId, name: 'Cash Wallet', type: AccountType.cash, balance: 1250, colorValue: 0xFF10B981),
      AccountModel(id: bankId, name: 'Chase Bank', type: AccountType.bank, balance: 15420.50, colorValue: 0xFF6366F1),
      AccountModel(id: mobileId, name: 'M-Pesa', type: AccountType.mobileMoney, balance: 3200, colorValue: 0xFFF59E0B),
      AccountModel(id: savingsId, name: 'Emergency Fund', type: AccountType.savings, balance: 8500, colorValue: 0xFF8B5CF6),
    ];
    for (final a in accounts) {
      await _accounts.save(a);
    }

    final now = DateTime.now();
    final txCategories = CategoryConstants.expenseCategories;
    final incomeCats = CategoryConstants.incomeCategories;

    for (int i = 0; i < 45; i++) {
      final daysAgo = i % 30;
      final date = now.subtract(Duration(days: daysAgo, hours: i % 12));
      final isIncome = i % 7 == 0;
      final accountIds = [cashId, bankId, mobileId, savingsId];
      await _transactions.save(TransactionModel(
        id: _uuid.v4(),
        type: isIncome ? TransactionType.income : TransactionType.expense,
        amount: isIncome ? 800 + (i * 50.0) % 2000 : 15 + (i * 23.7) % 350,
        categoryId: isIncome
            ? incomeCats[i % incomeCats.length].id
            : txCategories[i % txCategories.length].id,
        accountId: accountIds[i % accountIds.length],
        date: date,
        description: isIncome ? 'Monthly income' : 'Daily expense',
        notes: '',
      ));
    }

    await _budgets.save(BudgetModel(
      id: _uuid.v4(),
      month: now.month,
      year: now.year,
      totalLimit: 5000,
      categoryLimits: {
        'food': 600,
        'transport': 400,
        'bills': 800,
        'shopping': 500,
      },
    ));

    await _transfers.save(TransferModel(
      id: _uuid.v4(),
      fromAccountId: mobileId,
      toAccountId: bankId,
      amount: 500,
      date: now.subtract(const Duration(days: 3)),
      description: 'Mobile to bank transfer',
    ));

    await prefs.setBool(AppConstants.prefsDataSeeded, true);
  }
}
