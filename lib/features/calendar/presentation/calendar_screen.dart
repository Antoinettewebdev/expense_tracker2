import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_utils_helper.dart';
import '../../../core/utils/financial_analytics.dart';
import '../../../core/utils/transaction_actions.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../domain/enums/transaction_type.dart';
import '../../../domain/models/transaction_model.dart';
import '../../../providers/app_providers.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    _selected = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    final txsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: txsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (txs) {
          final dayTxs = _selected != null ? FinancialAnalytics.forDay(txs, _selected!) : <TransactionModel>[];
          double dayIncome = 0, dayExpense = 0;
          for (final t in dayTxs) {
            if (t.type == TransactionType.income) dayIncome += t.amount;
            if (t.type == TransactionType.expense) dayExpense += t.amount;
          }
          final monthSummary = FinancialAnalytics.summary(txs, month: _focused);

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: TableCalendar(
                  firstDay: DateTime(2020),
                  lastDay: DateTime(2030),
                  focusedDay: _focused,
                  selectedDayPredicate: (d) => _selected != null && isSameDay(d, _selected!),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selected = selected;
                      _focused = focused;
                    });
                  },
                  onPageChanged: (focused) => setState(() => _focused = focused),
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  eventLoader: (day) {
                    return txs.where((t) => DateUtilsHelper.isSameDay(t.date, day)).toList();
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _DayStat('Income', dayIncome, Colors.green, currency),
                    _DayStat('Expenses', dayExpense, Colors.red, currency),
                    _DayStat('Month Net', monthSummary.balance, Colors.blue, currency),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _selected != null ? DateUtilsHelper.formatDate(_selected!) : 'Select a date',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              Expanded(
                child: dayTxs.isEmpty
                    ? const Center(child: Text('No transactions on this day'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: dayTxs.length,
                        itemBuilder: (_, i) {
                          final tx = dayTxs[i];
                          return Card(
                            child: TransactionTile(
                              transaction: tx,
                              currency: currency,
                              showActions: true,
                              onEdit: () => TransactionActions.edit(context, tx),
                              onDelete: () => TransactionActions.delete(context, ref, tx),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DayStat extends StatelessWidget {
  const _DayStat(this.label, this.amount, this.color, this.currency);
  final String label;
  final double amount;
  final Color color;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          CurrencyFormatter.compact(amount, currency: currency),
          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ],
    );
  }
}
