import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';

class MoreMenuScreen extends ConsumerWidget {
  const MoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = [
      _MenuItem('Summary', 'Financial overview', Icons.summarize, '/summary'),
      _MenuItem('Monthly', 'Monthly trends', Icons.calendar_view_month, '/monthly'),
      _MenuItem('Accounts', 'Manage accounts', Icons.account_balance_wallet, '/accounts'),
      _MenuItem('Budget', 'Budget management', Icons.pie_chart, '/budget'),
      _MenuItem('Transfer', 'Between accounts', Icons.swap_horiz, '/transfer'),
      _MenuItem('Export', 'CSV, PDF, Excel', Icons.file_download, '/export'),
      _MenuItem('Settings', 'App preferences', Icons.settings, '/settings'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Explore', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          ...items.asMap().entries.map((entry) {
            final item = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: Colors.white, size: 22),
                ),
                title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(item.route),
              ),
            ).animate(delay: (entry.key * 50).ms).fadeIn().slideX(begin: 0.05);
          }),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.title, this.subtitle, this.icon, this.route);
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
}
