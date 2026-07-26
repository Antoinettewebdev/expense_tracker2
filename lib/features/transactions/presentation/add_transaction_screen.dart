import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/category_constants.dart';
import '../../../core/services/transaction_balance_service.dart';
import '../../../domain/enums/transaction_type.dart';
import '../../../domain/models/transaction_model.dart';
import '../../../providers/app_providers.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.transactionId});

  /// When set, screen opens in edit mode for an existing transaction.
  final String? transactionId;

  bool get isEditing => transactionId != null && transactionId!.isNotEmpty;

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  TransactionType _type = TransactionType.expense;
  String? _categoryId;
  String? _accountId;
  String? _toAccountId;
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _date = DateTime.now();
  TransactionModel? _original;
  bool _loaded = false;
  bool _notFound = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    } else {
      _loaded = true;
    }
  }

  Future<void> _loadExisting() async {
    final tx = await ref.read(transactionRepoProvider).getById(widget.transactionId!);
    if (!mounted) return;
    if (tx == null) {
      setState(() {
        _notFound = true;
        _loaded = true;
      });
      return;
    }
    setState(() => _loadForEdit(tx));
  }

  List<ExpenseCategory> get _categories =>
      _type == TransactionType.income ? CategoryConstants.incomeCategories : CategoryConstants.expenseCategories;

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadForEdit(TransactionModel tx) {
    _original = tx;
    _type = tx.type;
    _categoryId = tx.categoryId;
    _accountId = tx.accountId;
    _toAccountId = tx.toAccountId;
    _amountController.text = tx.amount.toStringAsFixed(2);
    _descController.text = tx.description;
    _notesController.text = tx.notes;
    _date = tx.date;
    _loaded = true;
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0 || _accountId == null || _categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields')),
      );
      return;
    }
    if (_type == TransactionType.transfer && _toAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a destination account')),
      );
      return;
    }

    final balanceService = TransactionBalanceService();
    final tx = TransactionModel(
      id: widget.isEditing ? widget.transactionId! : const Uuid().v4(),
      type: _type,
      amount: amount,
      categoryId: _categoryId!,
      accountId: _accountId!,
      date: _date,
      description: _descController.text,
      notes: _notesController.text,
      toAccountId: _toAccountId,
    );

    if (widget.isEditing && _original != null) {
      await balanceService.replace(_original!, tx);
    } else {
      await balanceService.apply(tx);
    }

    await ref.read(transactionRepoProvider).save(tx);

    if (!widget.isEditing) {
      final budget = await ref.read(budgetRepoProvider).getForMonth(_date.month, _date.year);
      if (budget != null && _type == TransactionType.expense) {
        final txs = await ref.read(transactionRepoProvider).getAll();
        final monthExp = txs
            .where((t) => t.type == TransactionType.expense && t.date.month == _date.month)
            .fold(0.0, (s, t) => s + t.amount);
        if (monthExp > budget.totalLimit * 0.8) {
          await ref.read(notificationServiceProvider).scheduleBudgetReminder(
                'Budget Alert',
                'You\'ve used ${((monthExp / budget.totalLimit) * 100).toStringAsFixed(0)}% of your monthly budget',
              );
        }
      }
    }

    refreshAllData(ref);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isEditing ? 'Transaction updated' : 'Transaction saved')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);

    if (!_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.isEditing ? 'Edit Transaction' : 'Add Transaction')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_notFound) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Transaction')),
        body: const Center(child: Text('Transaction not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Transaction' : 'Add Transaction'),
      ),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (accounts) {
          if (_accountId == null && accounts.isNotEmpty) {
            _accountId = accounts.first.id;
          }
          if (_categoryId == null) {
            _categoryId = _categories.first.id;
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SegmentedButton<TransactionType>(
                segments: TransactionType.values
                    .map((t) => ButtonSegment(value: t, label: Text(t.label)))
                    .toList(),
                selected: {_type},
                onSelectionChanged: (s) {
                  setState(() {
                    _type = s.first;
                    _categoryId = _categories.first.id;
                  });
                },
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Notes', prefixIcon: Icon(Icons.notes)),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Row(
                            children: [
                              Icon(c.icon, color: c.color, size: 20),
                              const SizedBox(width: 8),
                              Text(c.name),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _accountId,
                decoration: InputDecoration(
                  labelText: _type == TransactionType.transfer ? 'From Account' : 'Account',
                ),
                items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                onChanged: (v) => setState(() => _accountId = v),
              ),
              if (_type == TransactionType.transfer) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _toAccountId,
                  decoration: const InputDecoration(labelText: 'To Account'),
                  items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                  onChanged: (v) => setState(() => _toAccountId = v),
                ),
              ],
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Date & Time'),
                subtitle: Text(
                  '${_date.day}/${_date.month}/${_date.year} ${_date.hour}:${_date.minute.toString().padLeft(2, '0')}',
                ),
                trailing: const Icon(Icons.schedule),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 1)),
                  );
                  if (d == null) return;
                  if (!context.mounted) return;
                  final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
                  if (t != null) {
                    setState(() => _date = DateTime(d.year, d.month, d.day, t.hour, t.minute));
                  }
                },
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(widget.isEditing ? 'Update Transaction' : 'Save Transaction'),
              ),
            ],
          );
        },
      ),
    );
  }
}
