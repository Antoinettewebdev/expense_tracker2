import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/backup_service.dart';
import '../../../providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final currency = ref.watch(currencyProvider);
    final biometric = ref.watch(biometricEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Appearance'),
          ListTile(
            leading: const Icon(Icons.dark_mode),
            title: const Text('Theme'),
            subtitle: Text(themeMode.name),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              underline: const SizedBox.shrink(),
              items: ThemeMode.values
                  .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                  .toList(),
              onChanged: (m) {
                if (m != null) ref.read(themeModeProvider.notifier).setMode(m);
              },
            ),
          ),
          const _SectionHeader('General'),
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('Currency'),
            trailing: DropdownButton<String>(
              value: currency,
              underline: const SizedBox.shrink(),
              items: AppConstants.supportedCurrencies
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (c) {
                if (c != null) ref.read(currencyProvider.notifier).setCurrency(c);
              },
            ),
          ),
          const _SectionHeader('Security'),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Biometric Login'),
            subtitle: const Text('Use fingerprint or Face ID'),
            value: biometric,
            onChanged: (v) async {
              ref.read(biometricEnabledProvider.notifier).state = v;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(AppConstants.prefsBiometricEnabled, v);
            },
          ),
          ListTile(
            leading: const Icon(Icons.login),
            title: const Text('Account'),
            subtitle: const Text('Sign in with Google or email'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/auth'),
          ),
          const _SectionHeader('Data'),
          ListTile(
            leading: const Icon(Icons.backup),
            title: const Text('Backup Data'),
            subtitle: const Text('Export JSON backup'),
            onTap: () => BackupService().exportBackup(),
          ),
          ListTile(
            leading: const Icon(Icons.file_download),
            title: const Text('Export Reports'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/export'),
          ),
          const _SectionHeader('Notifications'),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Budget Reminders'),
            onTap: () => ref.read(notificationServiceProvider).scheduleBudgetReminder(
                  'Budget Reminder',
                  'Check your spending against your monthly budget',
                ),
          ),
          ListTile(
            leading: const Icon(Icons.today),
            title: const Text('Daily Expense Reminder'),
            onTap: () => ref.read(notificationServiceProvider).scheduleDailyReminder(),
          ),
          const _SectionHeader('About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('FinTrack'),
            subtitle: Text('Version 1.0.0 • Premium Expense Tracker'),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) context.push('/auth');
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
    );
  }
}
