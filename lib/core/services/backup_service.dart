import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/hive_service.dart';

class BackupService {
  Future<void> exportBackup() async {
    final data = <String, dynamic>{
      'transactions': HiveService.transactions.toMap(),
      'accounts': HiveService.accounts.toMap(),
      'budgets': HiveService.budgets.toMap(),
      'transfers': HiveService.transfers.toMap(),
      'exportedAt': DateTime.now().toIso8601String(),
    };
    final json = const JsonEncoder.withIndent('  ').convert(data);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/fintrack_backup.json');
    await file.writeAsString(json);
    await Share.shareXFiles([XFile(file.path)], text: 'FinTrack Backup');
  }

  Future<bool> restoreBackup(String path) async {
    try {
      final file = File(path);
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (json['transactions'] is Map) {
        await HiveService.transactions.clear();
        for (final e in (json['transactions'] as Map).entries) {
          await HiveService.transactions.put(e.key, e.value);
        }
      }
      if (json['accounts'] is Map) {
        await HiveService.accounts.clear();
        for (final e in (json['accounts'] as Map).entries) {
          await HiveService.accounts.put(e.key, e.value);
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
