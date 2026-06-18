import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/api_service.dart';

class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;
  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  final _apiService = ApiService();
  TransactionModel? _transaction;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransaction();
  }

  Future<void> _loadTransaction() async {
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.getTransactionById(widget.transactionId);
      if (result['status'] == 200) {
        setState(() {
          _transaction = TransactionModel.fromJson(result['data']);
        });
      }
    } catch (_) {}
    finally {
      setState(() => _isLoading = false);
    }
  }

  Color _statusColor(String s) {
    if (s == 'paid' || s == 'success') return AppColors.success;
    if (s == 'unpaid' || s == 'pending' || s == 'processing')
      return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        title: const Text('Detail Transaksi',
            style: TextStyle(color: AppColors.textPrimary)),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : _transaction == null
              ? const Center(
                  child: Text('Transaksi tidak ditemukan',
                      style: TextStyle(color: AppColors.textSecondary)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.primary.withAlpha(60)),
                        ),
                        child: Column(
                          children: [
                            // Header
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primaryDark
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.receipt_long_rounded,
                                      color: Colors.white, size: 24),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'No. Invoice',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 11,
                                          ),
                                        ),
                                        Text(
                                          _transaction!.invoiceNumber,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Details
                            _DetailRow(
                                label: 'Game',
                                value: _transaction!.categoryName ?? '-'),
                            _DetailRow(
                                label: 'Produk',
                                value: _transaction!.productName ?? '-'),
                            _DetailRow(
                                label: 'ID Game',
                                value: _transaction!.targetUserId),
                            if (_transaction!.targetZoneId != null)
                              _DetailRow(
                                  label: 'Zone ID',
                                  value: _transaction!.targetZoneId!),
                            _DetailRow(
                                label: 'Metode Bayar',
                                value:
                                    '${_transaction!.paymentMethodName} (${_transaction!.paymentMethodCode})'),
                            _DetailRow(
                              label: 'Tanggal',
                              value: _transaction!.createdAt != null
                                  ? DateFormat('dd MMMM yyyy HH:mm', 'id_ID')
                                      .format(DateTime.parse(
                                          _transaction!.createdAt!))
                                  : '-',
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Divider(color: AppColors.divider),
                            ),
                            _DetailRow(
                              label: 'Total Bayar',
                              value: CurrencyFormatter.format(
                                  _transaction!.amountPaidAsDouble),
                              isHighlight: true,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _StatusBadge(
                                    label: 'Pembayaran',
                                    status: _transaction!.paymentStatus,
                                    color: _statusColor(
                                        _transaction!.paymentStatus),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _StatusBadge(
                                    label: 'Pengiriman',
                                    status: _transaction!.deliveryStatus,
                                    color: _statusColor(
                                        _transaction!.deliveryStatus),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.info.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.info.withAlpha(60)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                color: AppColors.info, size: 20),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Jika pembayaran tidak dikonfirmasi dalam 24 jam, transaksi akan otomatis dibatalkan.',
                                style: TextStyle(
                                  color: AppColors.info,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isHighlight
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: isHighlight ? AppColors.primary : AppColors.textPrimary,
                fontSize: isHighlight ? 15 : 13,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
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
  const _StatusBadge({
    required this.label,
    required this.status,
    required this.color,
  });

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
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            status.toUpperCase(),
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
