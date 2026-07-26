import '../../core/services/hive_service.dart';
import '../../domain/models/transfer_model.dart';

class TransferRepository {
  Future<List<TransferModel>> getAll() async {
    final box = HiveService.transfers;
    return box.values
        .map((e) => TransferModel.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> save(TransferModel transfer) async {
    await HiveService.transfers.put(transfer.id, transfer.toMap());
  }

  Future<void> delete(String id) async {
    await HiveService.transfers.delete(id);
  }
}
