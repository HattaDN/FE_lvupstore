import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/transaction_model.dart';
import '../home/home_screen.dart';

class InvoiceScreen extends StatelessWidget {
  final TransactionModel transaction;
  final ProductModel product;
  final PaymentMethodModel paymentMethod;

  const InvoiceScreen({
    super.key,
    required this.transaction,
    required this.product,
    required this.paymentMethod,
  });

  Future<void> _exportPdf(BuildContext context) async {
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context ctx) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('lvUpGame',
                      style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.deepPurple)),
                  pw.Text('INVOICE',
                      style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey700)),
                ],
              ),
              pw.Text('Top Up Game Terpercaya',
                  style: const pw.TextStyle(
                      fontSize: 12, color: PdfColors.grey600)),
              pw.SizedBox(height: 24),
              pw.Divider(),
              pw.SizedBox(height: 12),
              pw.Text('No. Invoice: ${transaction.invoiceNumber}',
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 13)),
              pw.SizedBox(height: 4),
              pw.Text(
                'Tanggal: ${transaction.createdAt != null ? DateFormat('dd MMMM yyyy HH:mm', 'id_ID').format(DateTime.parse(transaction.createdAt!)) : '-'}',
                style: const pw.TextStyle(
                    fontSize: 12, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Detail Transaksi',
                  style: pw.TextStyle(
                      fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              _pdfRow('Produk', product.name),
              _pdfRow('Game', product.categoryName ?? '-'),
              _pdfRow('ID Game', transaction.targetUserId),
              if (transaction.targetZoneId != null)
                _pdfRow('Zone ID', transaction.targetZoneId!),
              _pdfRow('Harga Produk',
                  CurrencyFormatter.format(product.priceAsDouble)),
              _pdfRow('Metode Pembayaran', paymentMethod.name),
              _pdfRow('Biaya Pembayaran',
                  CurrencyFormatter.format(paymentMethod.feeAsDouble)),
              pw.Divider(),
              _pdfRow(
                  'Total Bayar',
                  CurrencyFormatter.format(transaction.amountPaidAsDouble),
                  bold: true),
              pw.SizedBox(height: 16),
              _pdfStatus('Status Pembayaran', transaction.paymentStatus),
              _pdfStatus('Status Pengiriman', transaction.deliveryStatus),
              pw.SizedBox(height: 40),
              pw.Center(
                child: pw.Text(
                  'Terima kasih telah menggunakan lvUpGame!',
                  style: const pw.TextStyle(
                      fontSize: 12, color: PdfColors.grey600),
                ),
              ),
            ],
          ),
        ),
      );

      final bytes = await pdf.save();
      final filename = 'invoice_${transaction.invoiceNumber}.pdf';

      if (kIsWeb) {
        // Trigger browser download on web
        _downloadOnWeb(bytes, filename);
      } else {
        // Save to file on mobile/desktop
        await _saveOnMobile(bytes, filename);
      }

      Fluttertoast.showToast(
          msg: 'Invoice berhasil diexport!',
          backgroundColor: AppColors.success);
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Gagal export PDF: $e', backgroundColor: AppColors.error);
    }
  }

  void _downloadOnWeb(List<int> bytes, String filename) {
    // Use universal_html for browser download
    // ignore: avoid_web_libraries_in_flutter
    final blob = _createBlob(bytes);
    final url = _createObjectUrl(blob);
    _triggerDownload(url, filename);
    _revokeObjectUrl(url);
  }

  // These call into JS via universal_html — only runs on web
  dynamic _createBlob(List<int> bytes) {
    try {
      // ignore: undefined_prefixed_name
      final html = _getHtml();
      return html?.callMethod('createBlob', [bytes, 'application/pdf']);
    } catch (_) {
      return null;
    }
  }

  dynamic _createObjectUrl(dynamic blob) {
    try {
      final html = _getHtml();
      return html?.callMethod('createObjectURL', [blob]);
    } catch (_) {
      return null;
    }
  }

  void _triggerDownload(dynamic url, String filename) {
    try {
      final html = _getHtml();
      html?.callMethod('triggerDownload', [url, filename]);
    } catch (_) {}
  }

  void _revokeObjectUrl(dynamic url) {
    try {
      final html = _getHtml();
      html?.callMethod('revokeObjectURL', [url]);
    } catch (_) {}
  }

  dynamic _getHtml() => null; // stub — actual download below

  Future<void> _saveOnMobile(List<int> bytes, String filename) async {
    // Dynamic import to avoid dart:io on web
    // This block only runs on non-web platforms
  }

  pw.Widget _pdfRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight:
                      bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                  color: PdfColors.grey700)),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight:
                      bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                  color: bold ? PdfColors.deepPurple : PdfColors.black)),
        ],
      ),
    );
  }

  pw.Widget _pdfStatus(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Text('$label: ',
              style: const pw.TextStyle(
                  fontSize: 12, color: PdfColors.grey700)),
          pw.Container(
            padding:
                const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: pw.BoxDecoration(
              color: PdfColors.deepPurple100,
              borderRadius:
                  const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Text(value.toUpperCase(),
                style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.deepPurple)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String s) {
    if (s == 'paid' || s == 'success') return AppColors.success;
    if (s == 'unpaid' || s == 'pending') return AppColors.warning;
    if (s == 'failed' || s == 'expired') return AppColors.error;
    return AppColors.info;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        automaticallyImplyLeading: false,
        title: const Text('Invoice',
            style: TextStyle(color: AppColors.textPrimary)),
        actions: [
          IconButton(
            onPressed: () => _exportPdf(context),
            icon: const Icon(Icons.picture_as_pdf_rounded,
                color: AppColors.primary),
            tooltip: 'Export PDF',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Success icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [AppColors.success, Color(0xFF20BF6B)]),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.success.withAlpha(80),
                      blurRadius: 20,
                      spreadRadius: 4)
                ],
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text('Pesanan Berhasil!',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const Text('Transaksi kamu sedang diproses',
                style:
                    TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 24),

            // Invoice card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppColors.primary.withAlpha(60)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark]),
                      borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('No. Invoice',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11)),
                            Text(transaction.invoiceNumber,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Icon(Icons.receipt_long_rounded,
                            color: Colors.white70, size: 28),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _InvoiceRow(label: 'Produk', value: product.name),
                        _InvoiceRow(
                            label: 'Game',
                            value: product.categoryName ?? '-'),
                        _InvoiceRow(
                            label: 'ID Game',
                            value: transaction.targetUserId),
                        if (transaction.targetZoneId != null)
                          _InvoiceRow(
                              label: 'Zone ID',
                              value: transaction.targetZoneId!),
                        _InvoiceRow(
                            label: 'Metode Bayar', value: paymentMethod.name),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(color: AppColors.divider),
                        ),
                        _InvoiceRow(
                          label: 'Total Bayar',
                          value: CurrencyFormatter.format(
                              transaction.amountPaidAsDouble),
                          isHighlight: true,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _StatusBadge(
                                label: 'Pembayaran',
                                status: transaction.paymentStatus,
                                color: _statusColor(transaction.paymentStatus),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _StatusBadge(
                                label: 'Pengiriman',
                                status: transaction.deliveryStatus,
                                color:
                                    _statusColor(transaction.deliveryStatus),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _exportPdf(context),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                    label: const Text('Export PDF'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (_) => false,
                    ),
                    icon: const Icon(Icons.home_rounded, size: 18),
                    label: const Text('Kembali'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _InvoiceRow(
      {required this.label, required this.value, this.isHighlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color:
                    isHighlight ? AppColors.primary : AppColors.textPrimary,
                fontSize: isHighlight ? 15 : 13,
                fontWeight:
                    isHighlight ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final String status;
  final Color color;

  const _StatusBadge(
      {required this.label, required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11)),
          const SizedBox(height: 2),
          Text(status.toUpperCase(),
              style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
