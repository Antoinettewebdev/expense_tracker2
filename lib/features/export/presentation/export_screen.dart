import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/export_service.dart';
import '../../../domain/models/transaction_model.dart';
import '../../../providers/app_providers.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  ExportFormat _format = ExportFormat.csv;
  ExportPeriod _period = ExportPeriod.monthly;
  DateTime? _start;
  DateTime? _end;
  bool _exporting = false;

  Future<void> _export() async {
    setState(() => _exporting = true);
    final txs = await ref.read(transactionRepoProvider).getAll();
    final now = DateTime.now();
    List<TransactionModel> filtered;
    switch (_period) {
      case ExportPeriod.daily:
        filtered = txs.where((t) =>
            t.date.year == now.year && t.date.month == now.month && t.date.day == now.day).toList();
      case ExportPeriod.weekly:
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        filtered = txs.where((t) => !t.date.isBefore(weekStart)).toList();
      case ExportPeriod.monthly:
        filtered = txs.where((t) => t.date.month == now.month && t.date.year == now.year).toList();
      case ExportPeriod.custom:
        filtered = txs.where((t) {
          if (_start != null && t.date.isBefore(_start!)) return false;
          if (_end != null && t.date.isAfter(_end!)) return false;
          return true;
        }).toList();
    }
    final currency = ref.read(currencyProvider);
    await ref.read(exportServiceProvider).exportTransactions(
          transactions: filtered,
          format: _format,
          currency: currency,
          title: 'FinTrack ${_period.name} Report',
        );
    setState(() => _exporting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export Data')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Export Format', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<ExportFormat>(
            segments: const [
              ButtonSegment(value: ExportFormat.csv, label: Text('CSV')),
              ButtonSegment(value: ExportFormat.pdf, label: Text('PDF')),
              ButtonSegment(value: ExportFormat.excel, label: Text('Excel')),
            ],
            selected: {_format},
            onSelectionChanged: (s) => setState(() => _format = s.first),
          ),
          const SizedBox(height: 24),
          Text('Report Period', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...ExportPeriod.values.map((p) => RadioListTile<ExportPeriod>(
                title: Text(p.name[0].toUpperCase() + p.name.substring(1)),
                value: p,
                groupValue: _period,
                onChanged: (v) => setState(() => _period = v!),
              )),
          if (_period == ExportPeriod.custom) ...[
            ListTile(
              title: const Text('Start Date'),
              subtitle: Text(_start?.toString().split(' ').first ?? 'Select'),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _start ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _start = d);
              },
            ),
            ListTile(
              title: const Text('End Date'),
              subtitle: Text(_end?.toString().split(' ').first ?? 'Select'),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _end ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _end = d);
              },
            ),
          ],
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: _exporting ? null : _export,
            icon: _exporting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.file_download),
            label: Text(_exporting ? 'Exporting...' : 'Export & Share'),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Included Data', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  const Text('• Transaction date, type, category'),
                  const Text('• Amount and description'),
                  const Text('• Account references'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
