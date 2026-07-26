import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';

class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.spent,
    required this.limit,
    required this.currency,
  });

  final double spent;
  final double limit;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final percent = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    final remaining = (limit - spent).clamp(0.0, double.infinity);
    final isOver = spent > limit;
    final color = isOver ? AppColors.danger : percent > 0.8 ? AppColors.accentOrange : AppColors.accent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircularPercentIndicator(
              radius: 40,
              lineWidth: 8,
              percent: percent,
              center: Text(
                '${(percent * 100).toInt()}%',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              progressColor: color,
              backgroundColor: color.withValues(alpha: 0.15),
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Monthly Budget', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${CurrencyFormatter.format(spent, currency: currency)} of ${CurrencyFormatter.format(limit, currency: currency)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOver ? 'Over budget!' : '${CurrencyFormatter.format(remaining, currency: currency)} remaining',
                    style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
