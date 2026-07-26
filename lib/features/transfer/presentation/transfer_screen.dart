import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_utils_helper.dart';
import '../../../domain/models/transfer_model.dart';
import '../../../providers/app_providers.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  String? _fromId;
  String? _toId;
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  DateTime _date = DateTime.now();

  Future<void> _deleteTransfer(BuildContext context, TransferModel transfer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transfer'),
        content: const Text('Reverse this transfer and remove it from history?'),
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
    await ref.read(accountRepoProvider).updateBalance(transfer.fromAccountId, transfer.amount);
    await ref.read(accountRepoProvider).updateBalance(transfer.toAccountId, -transfer.amount);
    await ref.read(transferRepoProvider).delete(transfer.id);
    refreshAllData(ref);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transfer deleted')),
      );
    }
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountController.text);
    if (_fromId == null || _toId == null || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields correctly')),
      );
      return;
    }
    if (_fromId == _toId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot transfer to the same account')),
      );
      return;
    }
    final transfer = TransferModel(
      id: const Uuid().v4(),
      fromAccountId: _fromId!,
      toAccountId: _toId!,
      amount: amount,
      date: _date,
      description: _descController.text,
    );
    await ref.read(transferRepoProvider).save(transfer);
    await ref.read(accountRepoProvider).updateBalance(_fromId!, -amount);
    await ref.read(accountRepoProvider).updateBalance(_toId!, amount);
    refreshAllData(ref);
    _amountController.clear();
    _descController.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transfer completed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final transfersAsync = ref.watch(transfersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer')),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (accounts) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            DropdownButtonFormField<String>(
                              value: _fromId,
                              decoration: const InputDecoration(labelText: 'From Account'),
                              items: accounts
                                  .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                                  .toList(),
                              onChanged: (v) => setState(() => _fromId = v),
                            ),
                            const SizedBox(height: 16),
                            const Icon(Icons.swap_vert, size: 32),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: _toId,
                              decoration: const InputDecoration(labelText: 'To Account'),
                              items: accounts
                                  .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                                  .toList(),
                              onChanged: (v) => setState(() => _toId = v),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: 'Amount ($currency)'),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _descController,
                              decoration: const InputDecoration(labelText: 'Description'),
                            ),
                            const SizedBox(height: 16),
                            ListTile(
                              title: const Text('Date'),
                              subtitle: Text(DateUtilsHelper.formatDate(_date)),
                              trailing: const Icon(Icons.calendar_today),
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _date,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) setState(() => _date = picked);
                              },
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _submit,
                                child: const Text('Transfer'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Transfer History', style: Theme.of(context).textTheme.titleLarge),
                    transfersAsync.when(
                      loading: () => const CircularProgressIndicator(),
                      error: (e, _) => Text('$e'),
                      data: (transfers) {
                        if (transfers.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: Text('No transfers yet')),
                          );
                        }
                        return Column(
                          children: transfers.map((t) {
                            final from = accounts.where((a) => a.id == t.fromAccountId).firstOrNull;
                            final to = accounts.where((a) => a.id == t.toAccountId).firstOrNull;
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.swap_horiz),
                                title: Text('${from?.name ?? '?'} → ${to?.name ?? '?'}'),
                                subtitle: Text(DateUtilsHelper.formatDate(t.date)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      CurrencyFormatter.format(t.amount, currency: currency),
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      tooltip: 'Delete',
                                      onPressed: () => _deleteTransfer(context, t),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
