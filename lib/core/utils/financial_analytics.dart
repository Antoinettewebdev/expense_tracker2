import '../../domain/enums/transaction_type.dart';
import '../../domain/models/transaction_model.dart';
import 'date_utils_helper.dart';

class FinancialSummary {
  const FinancialSummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.balance,
    required this.savings,
  });

  final double totalIncome;
  final double totalExpenses;
  final double balance;
  final double savings;
}

class CategorySpending {
  const CategorySpending({required this.categoryId, required this.amount, required this.percentage});

  final String categoryId;
  final double amount;
  final double percentage;
}

class FinancialAnalytics {
  static FinancialSummary summary(List<TransactionModel> txs, {DateTime? month}) {
  var filtered = txs;
    if (month != null) {
      filtered = txs.where((t) => DateUtilsHelper.isSameMonth(t.date, month)).toList();
    }
    double income = 0, expenses = 0;
    for (final t in filtered) {
      if (t.type == TransactionType.income) income += t.amount;
      if (t.type == TransactionType.expense) expenses += t.amount;
    }
    return FinancialSummary(
      totalIncome: income,
      totalExpenses: expenses,
      balance: income - expenses,
      savings: income > expenses ? income - expenses : 0,
    );
  }

  static List<CategorySpending> categoryBreakdown(
    List<TransactionModel> txs, {
    DateTime? month,
  }) {
    var filtered = txs.where((t) => t.type == TransactionType.expense);
    if (month != null) {
      filtered = filtered.where((t) => DateUtilsHelper.isSameMonth(t.date, month));
    }
    final map = <String, double>{};
    for (final t in filtered) {
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    final total = map.values.fold(0.0, (a, b) => a + b);
    if (total == 0) return [];
    return map.entries
        .map((e) => CategorySpending(
              categoryId: e.key,
              amount: e.value,
              percentage: (e.value / total) * 100,
            ))
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }

  static Map<int, double> monthlyExpenses(List<TransactionModel> txs, int year) {
    final result = <int, double>{};
    for (int m = 1; m <= 12; m++) {
      result[m] = 0;
    }
    for (final t in txs) {
      if (t.type == TransactionType.expense && t.date.year == year) {
        result[t.date.month] = (result[t.date.month] ?? 0) + t.amount;
      }
    }
    return result;
  }

  static Map<int, double> monthlyIncome(List<TransactionModel> txs, int year) {
    final result = <int, double>{};
    for (int m = 1; m <= 12; m++) {
      result[m] = 0;
    }
    for (final t in txs) {
      if (t.type == TransactionType.income && t.date.year == year) {
        result[t.date.month] = (result[t.date.month] ?? 0) + t.amount;
      }
    }
    return result;
  }

  static List<TransactionModel> forDay(List<TransactionModel> txs, DateTime day) {
    return txs.where((t) => DateUtilsHelper.isSameDay(t.date, day)).toList();
  }

  static String insight(List<TransactionModel> txs) {
    final now = DateTime.now();
    final current = summary(txs, month: now);
    final prev = summary(txs, month: DateTime(now.year, now.month - 1));
    if (current.totalExpenses > prev.totalExpenses * 1.2) {
      return 'Spending is up ${((current.totalExpenses / (prev.totalExpenses == 0 ? 1 : prev.totalExpenses) - 1) * 100).toStringAsFixed(0)}% vs last month. Consider reviewing your top categories.';
    }
    if (current.savings > 0) {
      return 'Great job! You\'re saving \$${current.savings.toStringAsFixed(0)} this month. Keep it up!';
    }
    return 'Track daily expenses to stay on top of your budget goals.';
  }
}
