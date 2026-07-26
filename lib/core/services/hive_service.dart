import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(AppConstants.hiveTransactionsBox),
      Hive.openBox(AppConstants.hiveAccountsBox),
      Hive.openBox(AppConstants.hiveBudgetsBox),
      Hive.openBox(AppConstants.hiveTransfersBox),
      Hive.openBox(AppConstants.hiveSettingsBox),
    ]);
  }

  static Box get transactions => Hive.box(AppConstants.hiveTransactionsBox);
  static Box get accounts => Hive.box(AppConstants.hiveAccountsBox);
  static Box get budgets => Hive.box(AppConstants.hiveBudgetsBox);
  static Box get transfers => Hive.box(AppConstants.hiveTransfersBox);
  static Box get settings => Hive.box(AppConstants.hiveSettingsBox);
}
