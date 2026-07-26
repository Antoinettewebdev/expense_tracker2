import '../../core/services/hive_service.dart';
import '../../domain/enums/transaction_type.dart';
import '../../domain/models/transaction_model.dart';

class TransactionRepository {
  Future<List<TransactionModel>> getAll() async {
    final box = HiveService.transactions;
    return box.values
        .map((e) => TransactionModel.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<TransactionModel?> getById(String id) async {
    final data = HiveService.transactions.get(id);
    if (data == null) return null;
    return TransactionModel.fromMap(Map<dynamic, dynamic>.from(data as Map));
  }

  Future<void> save(TransactionModel transaction) async {
    await HiveService.transactions.put(transaction.id, transaction.toMap());
  }

  Future<void> delete(String id) async {
    await HiveService.transactions.delete(id);
  }

  Future<List<TransactionModel>> search({
    String? query,
    TransactionType? type,
    String? categoryId,
    DateTime? start,
    DateTime? end,
    String? accountId,
  }) async {
    var list = await getAll();
    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list
          .where((t) =>
              t.description.toLowerCase().contains(q) ||
              t.notes.toLowerCase().contains(q))
          .toList();
    }
    if (type != null) list = list.where((t) => t.type == type).toList();
    if (categoryId != null) {
      list = list.where((t) => t.categoryId == categoryId).toList();
    }
    if (accountId != null) {
      list = list.where((t) => t.accountId == accountId).toList();
    }
    if (start != null) list = list.where((t) => !t.date.isBefore(start)).toList();
    if (end != null) list = list.where((t) => !t.date.isAfter(end)).toList();
    return list;
  }
}
