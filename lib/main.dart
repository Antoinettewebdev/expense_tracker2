import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/services/hive_service.dart';
import 'core/services/notification_service.dart';
import 'data/seed/mock_data_seeder.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await NotificationService().init();
  await MockDataSeeder().seedIfNeeded();

  final prefs = await SharedPreferences.getInstance();
  final onboardingDone = prefs.getBool(AppConstants.prefsOnboardingDone) ?? false;

  runApp(
    ProviderScope(
      child: FinTrackApp(onboardingDone: onboardingDone),
    ),
  );
}
