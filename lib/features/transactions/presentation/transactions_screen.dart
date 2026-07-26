import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/category_constants.dart';
import '../../../core/utils/transaction_actions.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../domain/enums/transaction_type.dart';
import '../../../providers/app_providers.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    final filter = ref.watch(transactionFilterProvider);
    final txsAsync = ref.watch(filteredTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          PopupMenuButton<TransactionType?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (type) {
              ref.read(transactionFilterProvider.notifier).state =
                  filter.copyWith(type: type, clearType: type == null);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: null, child: Text('All')),
              ...TransactionType.values.map((t) => PopupMenuItem(value: t, child: Text(t.label))),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(transactionFilterProvider.notifier).state =
                              filter.copyWith(query: '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                ref.read(transactionFilterProvider.notifier).state = filter.copyWith(query: v);
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                FilterChip(
                  label: const Text('All Categories'),
                  selected: filter.categoryId == null,
                  onSelected: (_) {
                    ref.read(transactionFilterProvider.notifier).state =
                        filter.copyWith(clearCategory: true);
                  },
                ),
                ...CategoryConstants.all.map((c) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        label: Text(c.name),
                        selected: filter.categoryId == c.id,
                        onSelected: (_) {
                          ref.read(transactionFilterProvider.notifier).state =
                              filter.copyWith(categoryId: c.id);
                        },
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: txsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (txs) {
                if (txs.isEmpty) {
                  return EmptyState(
                    title: 'No transactions found',
                    subtitle: 'Try adjusting your filters or add a new transaction',
                    icon: Icons.receipt_long,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => refreshAllData(ref),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: txs.length,
                    itemBuilder: (_, i) {
                      final tx = txs[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: TransactionTile(
                          transaction: tx,
                          currency: currency,
                          showActions: true,
                          onEdit: () => TransactionActions.edit(context, tx),
                          onDelete: () => TransactionActions.delete(context, ref, tx),
                        ),
                      );
                    },                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
