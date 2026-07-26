import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/transaction_actions.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../domain/enums/account_type.dart';
import '../../../domain/enums/transaction_type.dart';
import '../../../domain/models/account_model.dart';
import '../../../providers/app_providers.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final txsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddAccount(context, ref),
          ),
        ],
      ),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (accounts) {
          if (accounts.isEmpty) {
            return const Center(child: Text('No accounts yet'));
          }
          final txs = txsAsync.valueOrNull ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: accounts.length,
            itemBuilder: (_, i) {
              final account = accounts[i];
              final accountTxs = txs.where((t) => t.accountId == account.id).toList();
              double income = 0, expenses = 0;
              for (final t in accountTxs) {
                if (t.type == TransactionType.income) income += t.amount;
                if (t.type == TransactionType.expense) expenses += t.amount;
              }
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(account.colorValue).withValues(alpha: 0.2),
                    child: Icon(Icons.account_balance_wallet, color: Color(account.colorValue)),
                  ),
                  title: Text(account.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(account.type.label),
                  trailing: Text(
                    CurrencyFormatter.format(account.balance, currency: currency),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => _showEditAccount(context, ref, account),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            onPressed: () => _deleteAccount(context, ref, account),
                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                            label: const Text('Delete', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniStat('Income', income, Colors.green, currency),
                          _MiniStat('Expenses', expenses, Colors.red, currency),
                          _MiniStat('Txns', accountTxs.length.toDouble(), Colors.blue, currency, isCount: true),
                        ],
                      ),
                    ),
                    if (accountTxs.isNotEmpty)
                      ...accountTxs.take(5).map((t) => TransactionTile(
                            transaction: t,
                            currency: currency,
                            showActions: true,
                            onEdit: () => TransactionActions.edit(context, t),
                            onDelete: () => TransactionActions.delete(context, ref, t),
                          )),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showEditAccount(BuildContext context, WidgetRef ref, AccountModel account) {
    final nameController = TextEditingController(text: account.name);
    AccountType type = account.type;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Account Name')),
              const SizedBox(height: 16),
              DropdownButtonFormField<AccountType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: AccountType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.label))).toList(),
                onChanged: (v) => setModalState(() => type = v ?? account.type),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  if (nameController.text.isEmpty) return;
                  await ref.read(accountRepoProvider).save(account.copyWith(
                        name: nameController.text,
                        type: type,
                      ));
                  refreshAllData(ref);
                  if (context.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Changes'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref, AccountModel account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text('Delete "${account.name}"? Linked transactions will remain but this account will be removed.'),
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
    if (confirmed != true) return;
    await ref.read(accountRepoProvider).delete(account.id);
    refreshAllData(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account deleted')));
    }
  }

  void _showAddAccount(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    AccountType type = AccountType.cash;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Account Name')),
              const SizedBox(height: 16),
              DropdownButtonFormField<AccountType>(
                value: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: AccountType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) => setModalState(() => type = v ?? AccountType.cash),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  if (nameController.text.isEmpty) return;
                  await ref.read(accountRepoProvider).save(AccountModel(
                        id: const Uuid().v4(),
                        name: nameController.text,
                        type: type,
                        balance: 0,
                      ));
                  refreshAllData(ref);
                  if (context.mounted) Navigator.pop(ctx);
                },
                child: const Text('Add Account'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, this.color, this.currency, {this.isCount = false});
  final String label;
  final double value;
  final Color color;
  final String currency;
  final bool isCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          isCount ? value.toInt().toString() : CurrencyFormatter.compact(value, currency: currency),
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
