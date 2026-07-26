import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_utils_helper.dart';
import '../../../core/utils/financial_analytics.dart';
import '../../../core/widgets/charts/monthly_bar_chart.dart';
import '../../../providers/app_providers.dart';

class MonthlyScreen extends ConsumerStatefulWidget {
  const MonthlyScreen({super.key});

  @override
  ConsumerState<MonthlyScreen> createState() => _MonthlyScreenState();
}

class _MonthlyScreenState extends ConsumerState<MonthlyScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    final txsAsync = ref.watch(transactionsProvider);
    final year = _selectedMonth.year;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Overview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() {
              _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
            }),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() {
              _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
            }),
          ),
        ],
      ),
      body: txsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (txs) {
          final current = FinancialAnalytics.summary(txs, month: _selectedMonth);
          final prev = FinancialAnalytics.summary(
            txs,
            month: DateTime(_selectedMonth.year, _selectedMonth.month - 1),
          );
          final monthlyExp = FinancialAnalytics.monthlyExpenses(txs, year);
          final monthlyInc = FinancialAnalytics.monthlyIncome(txs, year);
          final expenseChange = prev.totalExpenses > 0
              ? ((current.totalExpenses - prev.totalExpenses) / prev.totalExpenses * 100)
              : 0.0;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                DateUtilsHelper.formatMonthYear(_selectedMonth),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _MonthCard(
                      'Income',
                      current.totalIncome,
                      currency,
                      Colors.green,
                      Icons.arrow_downward,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MonthCard(
                      'Expenses',
                      current.totalExpenses,
                      currency,
                      Colors.red,
                      Icons.arrow_upward,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: const Text('vs Previous Month'),
                  subtitle: Text(
                    expenseChange >= 0
                        ? 'Expenses up ${expenseChange.toStringAsFixed(1)}%'
                        : 'Expenses down ${expenseChange.abs().toStringAsFixed(1)}%',
                  ),
                  trailing: Icon(
                    expenseChange >= 0 ? Icons.trending_up : Icons.trending_down,
                    color: expenseChange >= 0 ? Colors.red : Colors.green,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Monthly Trends', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: MonthlyBarChart(expenses: monthlyExp, income: monthlyInc),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  title: const Text('Net Balance'),
                  trailing: Text(
                    CurrencyFormatter.format(current.balance, currency: currency),
                    style: TextStyle(
                      color: current.balance >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard(this.label, this.amount, this.currency, this.color, this.icon);
  final String label;
  final double amount;
  final String currency;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            Text(
              CurrencyFormatter.format(amount, currency: currency),
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
