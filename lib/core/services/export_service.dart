import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../domain/enums/transaction_type.dart';
import '../../domain/models/transaction_model.dart';
import '../constants/category_constants.dart';
import '../utils/currency_formatter.dart';

enum ExportFormat { csv, pdf, excel }

enum ExportPeriod { daily, weekly, monthly, custom }

class ExportService {
  Future<void> exportTransactions({
    required List<TransactionModel> transactions,
    required ExportFormat format,
    required String currency,
    String title = 'FinTrack Report',
  }) async {
    switch (format) {
      case ExportFormat.csv:
        await _exportCsv(transactions, currency);
      case ExportFormat.pdf:
        await _exportPdf(transactions, currency, title);
      case ExportFormat.excel:
        await _exportExcel(transactions, currency);
    }
  }

  Future<void> _exportCsv(List<TransactionModel> txs, String currency) async {
    final rows = <List<dynamic>>[
      ['Date', 'Type', 'Category', 'Amount', 'Description', 'Account'],
    ];
    for (final t in txs) {
      final cat = CategoryConstants.findById(t.categoryId);
      rows.add([
        DateFormat('yyyy-MM-dd HH:mm').format(t.date),
        t.type.label,
        cat.name,
        t.amount,
        t.description,
        t.accountId,
      ]);
    }
    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/fintrack_export.csv');
    await file.writeAsString(csv);
    await Share.shareXFiles([XFile(file.path)], text: 'FinTrack CSV Export');
  }

  Future<void> _exportPdf(
    List<TransactionModel> txs,
    String currency,
    String title,
  ) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, child: pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
          pw.SizedBox(height: 12),
          pw.Text('Generated: ${DateFormat('MMM d, yyyy').format(DateTime.now())}'),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['Date', 'Type', 'Category', 'Amount'],
            data: txs.take(100).map((t) {
              final cat = CategoryConstants.findById(t.categoryId);
              return [
                DateFormat('MMM d').format(t.date),
                t.type.label,
                cat.name,
                CurrencyFormatter.format(t.amount, currency: currency),
              ];
            }).toList(),
          ),
        ],
      ),
    );
    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/fintrack_export.pdf');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(file.path)], text: 'FinTrack PDF Export');
  }

  Future<void> _exportExcel(List<TransactionModel> txs, String currency) async {
    final excel = Excel.createExcel();
    final sheet = excel['Transactions'];
    sheet.appendRow([TextCellValue('Date'), TextCellValue('Type'), TextCellValue('Category'), TextCellValue('Amount'), TextCellValue('Description')]);
    for (final t in txs) {
      final cat = CategoryConstants.findById(t.categoryId);
      sheet.appendRow([
        TextCellValue(DateFormat('yyyy-MM-dd').format(t.date)),
        TextCellValue(t.type.label),
        TextCellValue(cat.name),
        DoubleCellValue(t.amount),
        TextCellValue(t.description),
      ]);
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/fintrack_export.xlsx');
    await file.writeAsBytes(excel.encode()!);
    await Share.shareXFiles([XFile(file.path)], text: 'FinTrack Excel Export');
  }
}
