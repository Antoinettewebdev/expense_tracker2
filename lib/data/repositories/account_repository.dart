import '../../core/services/hive_service.dart';
import '../../domain/models/account_model.dart';

class AccountRepository {
  Future<List<AccountModel>> getAll() async {
    final box = HiveService.accounts;
    return box.values
        .map((e) => AccountModel.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  Future<AccountModel?> getById(String id) async {
    final data = HiveService.accounts.get(id);
    if (data == null) return null;
    return AccountModel.fromMap(Map<dynamic, dynamic>.from(data as Map));
  }

  Future<void> save(AccountModel account) async {
    await HiveService.accounts.put(account.id, account.toMap());
  }

  Future<void> updateBalance(String id, double delta) async {
    final account = await getById(id);
    if (account != null) {
      await save(account.copyWith(balance: account.balance + delta));
    }
  }

  Future<void> delete(String id) async {
    await HiveService.accounts.delete(id);
  }
}
