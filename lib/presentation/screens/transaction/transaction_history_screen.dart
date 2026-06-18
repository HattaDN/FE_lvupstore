import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/api_service.dart';
import 'transaction_detail_screen.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen>
    with SingleTickerProviderStateMixin {
  final _apiService = ApiService();
  List<TransactionModel> _transactions = [];
  List<TransactionModel> _filtered = [];
  bool _isLoading = true;
  late TabController _tabController;

  final _tabs = ['Semua', 'Unpaid', 'Paid', 'Success', 'Failed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_onTabChange);
    _loadTransactions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChange() {
    if (!_tabController.indexIsChanging) _filterTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.getMyTransactions();
      if (result['status'] == 200) {
        final List<dynamic> data = result['data'];
        _transactions = data.map((e) => TransactionModel.fromJson(e)).toList();
        _filterTransactions();
      }
    } catch (_) {}
    finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterTransactions() {
    final idx = _tabController.index;
    setState(() {
      if (idx == 0) {
        _filtered = _transactions;
      } else if (idx == 1) {
        _filtered = _transactions
            .where((t) => t.paymentStatus == 'unpaid')
            .toList();
      } else if (idx == 2) {
        _filtered =
            _transactions.where((t) => t.paymentStatus == 'paid').toList();
      } else if (idx == 3) {
        _filtered = _transactions
            .where((t) => t.deliveryStatus == 'success')
            .toList();
      } else {
        _filtered = _transactions
            .where((t) =>
                t.paymentStatus == 'failed' ||
                t.paymentStatus == 'expired' ||
                t.deliveryStatus == 'failed')
            .toList();
      }
    });
  }

  Color _payStatusColor(String s) {
    switch (s) {
      case 'paid':
        return AppColors.success;
      case 'unpaid':
        return AppColors.warning;
      case 'expired':
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.info;
    }
  }

  Color _delStatusColor(String s) {
    switch (s) {
      case 'success':
        return AppColors.success;
      case 'processing':
        return AppColors.info;
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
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
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadTransactions,
              color: AppColors.primary,
              backgroundColor: AppColors.cardBackground,
              child: _filtered.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long_outlined,
                                  size: 64, color: AppColors.textHint),
                              SizedBox(height: 16),
                              Text(
                                'Belum ada transaksi',
                                style: TextStyle(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) {
                        final t = _filtered[i];
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TransactionDetailScreen(transactionId: t.id),
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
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
                                            fontSize: 11,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        t.createdAt != null
                                            ? DateFormat('dd MMM yyyy',
                                                    'id_ID')
                                                .format(DateTime.parse(
                                                    t.createdAt!))
                                            : '',
                                        style: const TextStyle(
                                          color: AppColors.textHint,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary
                                              .withAlpha(30),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.diamond_rounded,
                                          color: AppColors.accent,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              t.categoryName ?? 'Game',
                                              style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 11,
                                              ),
                                            ),
                                            Text(
                                              t.productName ?? '-',
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormatter.format(
                                            t.amountPaidAsDouble),
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      _StatusChip(
                                        label: t.paymentStatus,
                                        color: _payStatusColor(t.paymentStatus),
                                      ),
                                      const SizedBox(width: 6),
                                      _StatusChip(
                                        label: t.deliveryStatus,
                                        color:
                                            _delStatusColor(t.deliveryStatus),
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.textHint,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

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
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
