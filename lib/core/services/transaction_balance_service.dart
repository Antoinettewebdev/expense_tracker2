import '../../data/repositories/account_repository.dart';
import '../../domain/enums/transaction_type.dart';
import '../../domain/models/transaction_model.dart';

/// Applies or reverses account balance changes for a transaction.
class TransactionBalanceService {
  TransactionBalanceService({AccountRepository? accountRepo})
      : _accounts = accountRepo ?? AccountRepository();

  final AccountRepository _accounts;

  Future<void> apply(TransactionModel tx) async {
    switch (tx.type) {
      case TransactionType.income:
        await _accounts.updateBalance(tx.accountId, tx.amount);
      case TransactionType.expense:
        await _accounts.updateBalance(tx.accountId, -tx.amount);
      case TransactionType.transfer:
        await _accounts.updateBalance(tx.accountId, -tx.amount);
        if (tx.toAccountId != null) {
          await _accounts.updateBalance(tx.toAccountId!, tx.amount);
        }
    }
  }

  Future<void> reverse(TransactionModel tx) async {
    switch (tx.type) {
      case TransactionType.income:
        await _accounts.updateBalance(tx.accountId, -tx.amount);
      case TransactionType.expense:
        await _accounts.updateBalance(tx.accountId, tx.amount);
      case TransactionType.transfer:
        await _accounts.updateBalance(tx.accountId, tx.amount);
        if (tx.toAccountId != null) {
          await _accounts.updateBalance(tx.toAccountId!, -tx.amount);
        }
    }
  }

  Future<void> replace(TransactionModel oldTx, TransactionModel newTx) async {
    await reverse(oldTx);
    await apply(newTx);
  }
}
