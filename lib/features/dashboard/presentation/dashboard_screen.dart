import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/financial_analytics.dart';
import '../../../core/utils/transaction_actions.dart';
import '../../../core/widgets/balance_card.dart';
import '../../../core/widgets/budget_progress_card.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../providers/app_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final balance = ref.watch(totalBalanceProvider);
    final summary = ref.watch(financialSummaryProvider);
    final txsAsync = ref.watch(transactionsProvider);
    final budgetAsync = ref.watch(currentBudgetProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => refreshAllData(ref),
          child: txsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (txs) {
              final insight = FinancialAnalytics.insight(txs);
              final recent = txs.take(5).toList();
              final budget = budgetAsync.valueOrNull;

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Good day 👋', style: Theme.of(context).textTheme.bodyMedium),
                              Text('Dashboard', style: Theme.of(context).textTheme.headlineMedium),
                            ],
                          ),
                          IconButton(
                            onPressed: () => context.push('/settings'),
                            icon: const Icon(Icons.notifications_outlined),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          BalanceCard(
                            balance: balance,
                            currency: currency,
                            income: summary.totalIncome,
                            expenses: summary.totalExpenses,
                            savings: summary.savings,
                          ).animate().fadeIn(duration: 500.ms),
                          const SizedBox(height: 20),
                          if (budget != null)
                            BudgetProgressCard(
                              spent: summary.totalExpenses,
                              limit: budget.totalLimit,
                              currency: currency,
                            ),
                          const SizedBox(height: 20),
                          GlassCard(
                            child: Row(
                              children: [
                                Icon(Icons.lightbulb_outline, color: Theme.of(context).colorScheme.primary),
                                const SizedBox(width: 12),
                                Expanded(child: Text(insight, style: Theme.of(context).textTheme.bodyMedium)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _QuickStatsRow(summary: summary, currency: currency),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const SectionHeader(
                        title: 'Recent Transactions',
                      ),
                    ),
                  ),
                  if (recent.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('No transactions yet')),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final tx = recent[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TransactionTile(
                              transaction: tx,
                              currency: currency,
                              showActions: true,
                              onEdit: () => TransactionActions.edit(context, tx),
                              onDelete: () => TransactionActions.delete(context, ref, tx),
                            ),
                          );
                        },
                        childCount: recent.length,
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow({required this.summary, required this.currency});

  final FinancialSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatCard('Income', summary.totalIncome, Icons.trending_up, Colors.green)),
        const SizedBox(width: 12),
        Expanded(child: _StatCard('Expenses', summary.totalExpenses, Icons.trending_down, Colors.red)),
        const SizedBox(width: 12),
        Expanded(child: _StatCard('Net', summary.balance, Icons.account_balance, Colors.blue)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value, this.icon, this.color);
  final String label;
  final double value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              value.toStringAsFixed(0),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
