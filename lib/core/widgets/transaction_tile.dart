import 'package:flutter/material.dart';
import '../constants/category_constants.dart';
import '../../domain/enums/transaction_type.dart';
import '../../domain/models/transaction_model.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_utils_helper.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.currency,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.showActions = false,
  });

  final TransactionModel transaction;
  final String currency;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  Widget _actionIcon({
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = CategoryConstants.findById(transaction.categoryId);
    final isIncome = transaction.type == TransactionType.income;
    final isTransfer = transaction.type == TransactionType.transfer;
    final amountColor = isIncome
        ? AppColors.accent
        : isTransfer
            ? AppColors.primary
            : AppColors.danger;
    final prefix = isIncome ? '+' : isTransfer ? '' : '-';
    final amountText = '$prefix${CurrencyFormatter.format(transaction.amount, currency: currency)}';

    final hasActions = showActions && (onEdit != null || onDelete != null);

    Widget trailing;
    if (hasActions) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            amountText,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(width: 4),
          if (onEdit != null)
            _actionIcon(
              icon: Icons.edit_outlined,
              onPressed: onEdit!,
            ),
          if (onDelete != null)
            _actionIcon(
              icon: Icons.delete_outline,
              onPressed: onDelete!,
              color: AppColors.danger,
            ),
        ],
      );
    } else {
      trailing = Text(
        amountText,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: amountColor,
              fontWeight: FontWeight.w700,
            ),
      );
    }

    return ListTile(
      onTap: onTap ?? onEdit,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      visualDensity: VisualDensity.standard,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: category.color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(category.icon, color: category.color, size: 22),
      ),
      title: Text(
        transaction.description.isNotEmpty ? transaction.description : category.name,
        style: Theme.of(context).textTheme.titleMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${DateUtilsHelper.relative(transaction.date)} · ${DateUtilsHelper.formatTime(transaction.date)}',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      trailing: trailing,
    );
  }
}
