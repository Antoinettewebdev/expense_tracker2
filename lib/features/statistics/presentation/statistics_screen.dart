import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/financial_analytics.dart';
import '../../../core/widgets/charts/category_pie_chart.dart';
import '../../../core/widgets/charts/monthly_bar_chart.dart';
import '../../../core/widgets/charts/trend_line_chart.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../domain/enums/transaction_type.dart';
import '../../../providers/app_providers.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txsAsync = ref.watch(transactionsProvider);
    final year = DateTime.now().year;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Weekly'), Tab(text: 'Monthly'), Tab(text: 'Yearly')],
        ),
      ),
      body: txsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (txs) {
          final categoryData = FinancialAnalytics.categoryBreakdown(txs, month: DateTime.now());
          final monthlyExp = FinancialAnalytics.monthlyExpenses(txs, year);
          final monthlyInc = FinancialAnalytics.monthlyIncome(txs, year);
          final weeklyTrend = List.generate(7, (i) {
            final day = DateTime.now().subtract(Duration(days: 6 - i));
            return txs
                .where((t) =>
                    t.type == TransactionType.expense &&
                    t.date.year == day.year &&
                    t.date.month == day.month &&
                    t.date.day == day.day)
                .fold(0.0, (s, t) => s + t.amount);
          });

          return TabBarView(
            controller: _tabController,
            children: [
              _buildCharts(context, categoryData, weeklyTrend, monthlyExp, monthlyInc, isWeekly: true),
              _buildCharts(context, categoryData, weeklyTrend, monthlyExp, monthlyInc),
              _buildCharts(context, categoryData, weeklyTrend, monthlyExp, monthlyInc, isYearly: true),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCharts(
    BuildContext context,
    List<CategorySpending> categoryData,
    List<double> weeklyTrend,
    Map<int, double> monthlyExp,
    Map<int, double> monthlyInc, {
    bool isWeekly = false,
    bool isYearly = false,
  }) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Spending by Category', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        GlassCard(child: CategoryPieChart(data: categoryData)),
        const SizedBox(height: 24),
        Text(isWeekly ? 'Weekly Trend' : 'Monthly Expenses vs Income', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        GlassCard(
          child: isWeekly
              ? TrendLineChart(values: weeklyTrend)
              : MonthlyBarChart(expenses: monthlyExp, income: monthlyInc),
        ),
        const SizedBox(height: 24),
        Text('Spending Trend', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        GlassCard(
          child: TrendLineChart(
            values: monthlyExp.values.toList(),
          ),
        ),
      ],
    );
  }
}
