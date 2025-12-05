import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../domain/models/earnings_report_data.dart';

class EarningsReportGenerator {
  Future<void> generateAndShare(EarningsReportData data) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader(data),
          pw.SizedBox(height: 20),
          _buildSummary(data),
          pw.SizedBox(height: 20),
          _buildDailyChart(data),
          pw.SizedBox(height: 20),
          _buildTransactionsTable(data),
        ],
      ),
    );

    await Printing.sharePdf(
        bytes: await doc.save(), filename: 'earnings_report_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf');
  }

  pw.Widget _buildHeader(EarningsReportData data) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Homigoe Provider Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.Text('Provider: ${data.providerName}'),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('Generated: ${DateFormat('dd MMM yyyy').format(DateTime.now())}'),
            pw.Text(
                'Period: ${DateFormat('dd MMM').format(data.periodStart)} - ${DateFormat('dd MMM').format(data.periodEnd)}'),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildSummary(EarningsReportData data) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Total Earnings', _formatCurrency(data.totalEarnings)),
          _buildSummaryItem('Jobs Completed', data.completedJobs.toString()),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
        pw.Text(value, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  pw.Widget _buildDailyChart(EarningsReportData data) {
    // Basic bar chart simulation using containers
    if (data.dailyEarnings.isEmpty) return pw.Container();

    final maxEarning = data.dailyEarnings.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
    final chartHeight = 100.0;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Daily Earnings', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Container(
          height: chartHeight,
          child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: data.dailyEarnings.map((e) {
                final height = maxEarning > 0 ? (e.amount / maxEarning) * chartHeight : 0.0;
                return pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Container(
                      width: 20,
                      height: height,
                      color: PdfColors.blue,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(DateFormat('dd').format(e.date), style: const pw.TextStyle(fontSize: 8)),
                  ],
                );
              }).toList()),
        ),
      ],
    );
  }

  pw.Widget _buildTransactionsTable(EarningsReportData data) {
    return pw.Table.fromTextArray(
      headers: ['Date', 'Description', 'Type', 'Amount'],
      data: data.transactions.map((t) {
        return [
          DateFormat('MMM dd, HH:mm').format(t.date),
          t.description,
          t.type,
          _formatCurrency(t.amount),
        ];
      }).toList(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
      cellAlignment: pw.Alignment.centerLeft,
      cellAlignments: {3: pw.Alignment.centerRight},
    );
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(symbol: '₹', decimalDigits: 2, locale: 'en_IN').format(amount);
  }
}
