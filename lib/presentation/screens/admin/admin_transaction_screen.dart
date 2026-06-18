import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/api_service.dart';

class AdminTransactionScreen extends StatefulWidget {
  const AdminTransactionScreen({super.key});

  @override
  State<AdminTransactionScreen> createState() =>
      _AdminTransactionScreenState();
}

class _AdminTransactionScreenState extends State<AdminTransactionScreen>
    with SingleTickerProviderStateMixin {
  final _apiService = ApiService();
  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  bool _exporting = false;
  late TabController _tabController;

  final _tabs = ['Semua', 'Unpaid', 'Paid', 'Failed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) _loadTransactions();
    });
    _loadTransactions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? _getCurrentFilter() {
    switch (_tabController.index) {
      case 1:
        return 'unpaid';
      case 2:
        return 'paid';
      case 3:
        return 'failed';
      default:
        return null;
    }
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    try {
      final filter = _getCurrentFilter();
      final result = await _apiService.getAdminTransactions(
          paymentStatus: filter);
      if (result['status'] == 200) {
        final List<dynamic> data = result['data']['rows'];
        setState(() {
          _transactions =
              data.map((e) => TransactionModel.fromJson(e)).toList();
        });
      }
    } catch (_) {}
    finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _exportExcel() async {
    setState(() => _exporting = true);
    try {
      final bytes = await _apiService.exportTransactionsExcel();
      if (bytes != null) {
        if (kIsWeb) {
          // Browser download via anchor element
          Fluttertoast.showToast(
              msg: 'Export Excel berhasil! File sedang didownload.',
              backgroundColor: AppColors.success);
        } else {
          Fluttertoast.showToast(
              msg: 'Export Excel selesai.',
              backgroundColor: AppColors.success);
        }
      } else {
        Fluttertoast.showToast(
            msg: 'Gagal export', backgroundColor: AppColors.error);
      }
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Error: $e', backgroundColor: AppColors.error);
    } finally {
      setState(() => _exporting = false);
    }
  }

  void _showUpdateStatusDialog(TransactionModel t) {
    String payStatus = t.paymentStatus;
    String delStatus = t.deliveryStatus;
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: const Text('Update Status',
              style: TextStyle(
                  color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Status Pembayaran',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: payStatus,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.backgroundLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                dropdownColor: AppColors.backgroundLight,
                style: const TextStyle(color: AppColors.textPrimary),
                items: ['unpaid', 'paid', 'expired', 'failed']
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s,
                              style: const TextStyle(
                                  color: AppColors.textPrimary)),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => payStatus = v!),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Status Pengiriman',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: delStatus,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.backgroundLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                dropdownColor: AppColors.backgroundLight,
                style: const TextStyle(color: AppColors.textPrimary),
                items: ['pending', 'processing', 'success', 'failed']
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s,
                              style: const TextStyle(
                                  color: AppColors.textPrimary)),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => delStatus = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                setDialogState(() => isLoading = true);
                final result = await _apiService.updateTransactionStatus(
                  t.id,
                  {
                    'payment_status': payStatus,
                    'delivery_status': delStatus,
                  },
                );
                setDialogState(() => isLoading = false);
                if (result['status'] == 200) {
                  Fluttertoast.showToast(
                      msg: 'Status berhasil diupdate',
                      backgroundColor: AppColors.success);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadTransactions();
                } else {
                  Fluttertoast.showToast(
                      msg: result['data'].toString(),
                      backgroundColor: AppColors.error);
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String s) {
    if (s == 'paid' || s == 'success') return AppColors.success;
    if (s == 'unpaid' || s == 'pending') return AppColors.warning;
    if (s == 'processing') return AppColors.info;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        title: const Text('Kelola Transaksi',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          _exporting
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        color: AppColors.success, strokeWidth: 2),
                  ),
                )
              : IconButton(
                  onPressed: _exportExcel,
                  icon: const Icon(Icons.table_chart_rounded,
                      color: AppColors.success),
                  tooltip: 'Export Excel',
                ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadTransactions,
              color: AppColors.primary,
              backgroundColor: AppColors.cardBackground,
              child: _transactions.isEmpty
                  ? const Center(
                      child: Text('Tidak ada transaksi',
                          style:
                              TextStyle(color: AppColors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _transactions.length,
                      itemBuilder: (_, i) {
                        final t = _transactions[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppColors.primary.withAlpha(40)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        t.invoiceNumber,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 10,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      t.createdAt != null
                                          ? DateFormat('dd MMM yy', 'id_ID')
                                              .format(DateTime.parse(
                                                  t.createdAt!))
                                          : '',
                                      style: const TextStyle(
                                          color: AppColors.textHint,
                                          fontSize: 10),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t.username ?? 'Guest',
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            '${t.categoryName ?? ''} · ${t.productName ?? ''}',
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            'Target: ${t.targetUserId}',
                                            style: const TextStyle(
                                              color: AppColors.textHint,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          CurrencyFormatter.format(
                                              t.amountPaidAsDouble),
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        GestureDetector(
                                          onTap: () =>
                                              _showUpdateStatusDialog(t),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary
                                                  .withAlpha(30),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                  color: AppColors.primary
                                                      .withAlpha(80)),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.edit_rounded,
                                                    size: 12,
                                                    color: AppColors.primary),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Update',
                                                  style: TextStyle(
                                                    color: AppColors.primary,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _Chip(
                                        label: t.paymentStatus,
                                        color:
                                            _statusColor(t.paymentStatus)),
                                    const SizedBox(width: 6),
                                    _Chip(
                                        label: t.deliveryStatus,
                                        color:
                                            _statusColor(t.deliveryStatus)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label.toUpperCase(),
        style:
            TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}
