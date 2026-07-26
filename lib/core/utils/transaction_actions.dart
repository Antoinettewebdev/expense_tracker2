import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/transaction_model.dart';
import '../services/transaction_balance_service.dart';
import '../../providers/app_providers.dart';

class TransactionActions {
  static Future<void> delete(
    BuildContext context,
    WidgetRef ref,
    TransactionModel transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text(
          'Delete "${transaction.description.isNotEmpty ? transaction.description : 'this transaction'}"? This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await TransactionBalanceService().reverse(transaction);
    await ref.read(transactionRepoProvider).delete(transaction.id);
    refreshAllData(ref);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction deleted')),
      );
    }
  }

  static void edit(BuildContext context, TransactionModel transaction) {
    context.push('/edit/${transaction.id}');
  }
}
