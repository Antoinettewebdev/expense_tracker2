import '../../core/services/hive_service.dart';
import '../../domain/models/budget_model.dart';

class BudgetRepository {
  Future<List<BudgetModel>> getAll() async {
    final box = HiveService.budgets;
    return box.values
        .map((e) => BudgetModel.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  Future<BudgetModel?> getForMonth(int month, int year) async {
    final all = await getAll();
    try {
      return all.firstWhere((b) => b.month == month && b.year == year);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(BudgetModel budget) async {
    await HiveService.budgets.put(budget.id, budget.toMap());
  }
}
