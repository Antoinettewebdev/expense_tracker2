import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/category_constants.dart';
import '../../../domain/enums/account_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/financial_analytics.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../providers/app_providers.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final txsAsync = ref.watch(transactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final budgetAsync = ref.watch(currentBudgetProvider);
    final balance = ref.watch(totalBalanceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Financial Summary')),
      body: txsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (txs) {
          final summary = FinancialAnalytics.summary(txs);
          final categories = FinancialAnalytics.categoryBreakdown(txs);
          final insight = FinancialAnalytics.insight(txs);
          final accounts = accountsAsync.valueOrNull ?? [];
          final budget = budgetAsync.valueOrNull;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _SummaryTile('Total Income', summary.totalIncome, Colors.green, currency),
              _SummaryTile('Total Expenses', summary.totalExpenses, Colors.red, currency),
              _SummaryTile('Remaining Balance', balance, Colors.blue, currency),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Smart Insight', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(insight),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Accounts Overview', style: Theme.of(context).textTheme.titleLarge),
              ...accounts.map((a) => Card(
                    child: ListTile(
                      title: Text(a.name),
                      subtitle: Text(a.type.label),
                      trailing: Text(
                        CurrencyFormatter.format(a.balance, currency: currency),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  )),
              const SizedBox(height: 20),
              if (budget != null) ...[
                Text('Budget Overview', style: Theme.of(context).textTheme.titleLarge),
                Card(
                  child: ListTile(
                    title: const Text('Monthly Budget'),
                    subtitle: Text('${((summary.totalExpenses / budget.totalLimit) * 100).toStringAsFixed(0)}% used'),
                    trailing: Text(CurrencyFormatter.format(budget.totalLimit, currency: currency)),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text('Category Breakdown', style: Theme.of(context).textTheme.titleLarge),
              ...categories.take(8).map((c) {
                final cat = CategoryConstants.findById(c.categoryId);
                return Card(
                  child: ListTile(
                    leading: Icon(cat.icon, color: cat.color),
                    title: Text(cat.name),
                    trailing: Text(
                      '${c.percentage.toStringAsFixed(1)}%',
                      style: TextStyle(color: cat.color, fontWeight: FontWeight.w700),
                    ),
                    subtitle: LinearProgressIndicator(
                      value: c.percentage / 100,
                      backgroundColor: cat.color.withValues(alpha: 0.15),
                      color: cat.color,
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile(this.label, this.amount, this.color, this.currency);
  final String label;
  final double amount;
  final Color color;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(label),
        trailing: Text(
          CurrencyFormatter.format(amount, currency: currency),
          style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
    );
  }
}
