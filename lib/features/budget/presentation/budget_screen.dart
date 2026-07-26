import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/category_constants.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/financial_analytics.dart';
import '../../../core/widgets/budget_progress_card.dart';
import '../../../domain/enums/transaction_type.dart';
import '../../../domain/models/budget_model.dart';
import '../../../providers/app_providers.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final txsAsync = ref.watch(transactionsProvider);
    final budgetAsync = ref.watch(currentBudgetProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editBudget(context, ref, budgetAsync.valueOrNull),
          ),
        ],
      ),
      body: txsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (txs) {
          final summary = FinancialAnalytics.summary(txs, month: DateTime.now());
          final budget = budgetAsync.valueOrNull;
          final limit = budget?.totalLimit ?? 5000;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              BudgetProgressCard(
                spent: summary.totalExpenses,
                limit: limit,
                currency: currency,
              ),
              if (summary.totalExpenses > limit * 0.8)
                Card(
                  color: Colors.orange.shade50,
                  child: const ListTile(
                    leading: Icon(Icons.warning_amber, color: Colors.orange),
                    title: Text('Budget Alert'),
                    subtitle: Text('You\'re approaching your monthly budget limit!'),
                  ),
                ),
              const SizedBox(height: 24),
              Text('Category Budgets', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...CategoryConstants.expenseCategories.map((cat) {
                final catLimit = budget?.categoryLimits[cat.id] ?? 0.0;
                final spent = txs
                    .where((t) =>
                        t.type == TransactionType.expense &&
                        t.categoryId == cat.id &&
                        t.date.month == DateTime.now().month &&
                        t.date.year == DateTime.now().year)
                    .fold(0.0, (s, t) => s + t.amount);
                final pct = catLimit > 0 ? (spent / catLimit).clamp(0.0, 1.0) : 0.0;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(cat.icon, color: cat.color),
                    title: Text(cat.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: pct, color: cat.color, backgroundColor: cat.color.withValues(alpha: 0.15)),
                        const SizedBox(height: 4),
                        Text(
                          catLimit > 0
                              ? '${CurrencyFormatter.format(spent, currency: currency)} / ${CurrencyFormatter.format(catLimit, currency: currency)}'
                              : 'Spent: ${CurrencyFormatter.format(spent, currency: currency)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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

  void _editBudget(BuildContext context, WidgetRef ref, BudgetModel? existing) {
    final limitController = TextEditingController(text: existing?.totalLimit.toString() ?? '5000');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Monthly Budget'),
        content: TextField(
          controller: limitController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Total Limit'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final now = DateTime.now();
              final limit = double.tryParse(limitController.text) ?? 5000;
              await ref.read(budgetRepoProvider).save(BudgetModel(
                    id: existing?.id ?? const Uuid().v4(),
                    month: now.month,
                    year: now.year,
                    totalLimit: limit,
                    categoryLimits: existing?.categoryLimits ?? {},
                  ));
              refreshAllData(ref);
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
