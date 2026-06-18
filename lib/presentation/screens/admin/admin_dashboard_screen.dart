import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/storage_helper.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/api_service.dart';
import '../auth/login_screen.dart';
import 'admin_category_screen.dart';
import 'admin_product_screen.dart';
import 'admin_payment_screen.dart';
import 'admin_transaction_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _apiService = ApiService();
  int _selectedIndex = 0;

  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _username;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = await StorageHelper.getUser();
    setState(() => _username = user?['username']);

    try {
      final results = await Future.wait([
        _apiService.getCategories(),
        _apiService.getProducts(),
        _apiService.getTransactionStats(),
      ]);

      if (results[0]['status'] == 200) {
        final List<dynamic> data = results[0]['data'];
        _categories = data.map((e) => CategoryModel.fromJson(e)).toList();
      }
      if (results[1]['status'] == 200) {
        final List<dynamic> data = results[1]['data'];
        _products = data.map((e) => ProductModel.fromJson(e)).toList();
      }
      if (results[2]['status'] == 200) {
        _stats = results[2]['data'];
      }
    } catch (_) {}

    setState(() => _isLoading = false);
  }

  Future<void> _logout() async {
    await StorageHelper.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  List<PieChartSectionData> _buildChartSections() {
    if (_stats == null) return [];
    final rawData = _stats!['revenueByCategory'] as List<dynamic>? ?? [];
    final colors = [
      AppColors.primary, AppColors.secondary, AppColors.success,
      AppColors.accent, AppColors.info, AppColors.warning,
    ];
    return List.generate(
      rawData.length.clamp(0, 6),
      (i) {
        final item = rawData[i];
        final total = double.tryParse(item['total'].toString()) ?? 0;
        final cat = item['category']?.toString() ?? '-';
        return PieChartSectionData(
          color: colors[i % colors.length],
          value: total,
          title: cat.length > 8 ? '${cat.substring(0, 7)}…' : cat,
          radius: 60,
          titleStyle: const TextStyle(
            color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold,
          ),
        );
      },
    );
  }

  Widget _buildDashboard() {
    final totalTransactions = _stats?['totalTransactions'] ?? 0;
    final paidCount = _stats?['paidCount'] ?? 0;
    final unpaidCount = _stats?['unpaidCount'] ?? 0;
    final totalRevenue = _stats?['totalRevenue'] ?? 0;
    final activeCategories =
        _categories.where((c) => c.status == 'active').length;
    final readyProducts = _products.where((p) => p.status == 'ready').length;

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      backgroundColor: AppColors.cardBackground,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.admin_panel_settings_rounded,
                      color: Colors.white, size: 36),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Admin Panel',
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text('Halo, ${_username ?? 'Admin'}!',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Revenue highlight
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(20),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.success.withAlpha(80)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet_rounded,
                      color: AppColors.success, size: 32),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Pendapatan',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                      Text(
                        CurrencyFormatter.format(totalRevenue),
                        style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            const Text('Statistik',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _StatCard(
                    icon: Icons.receipt_rounded,
                    label: 'Total Transaksi',
                    value: totalTransactions.toString(),
                    color: AppColors.primary),
                _StatCard(
                    icon: Icons.check_circle_rounded,
                    label: 'Transaksi Paid',
                    value: paidCount.toString(),
                    color: AppColors.success),
                _StatCard(
                    icon: Icons.pending_actions_rounded,
                    label: 'Belum Bayar',
                    value: unpaidCount.toString(),
                    color: AppColors.warning),
                _StatCard(
                    icon: Icons.gamepad_rounded,
                    label: 'Game Aktif',
                    value: activeCategories.toString(),
                    color: AppColors.info),
                _StatCard(
                    icon: Icons.diamond_rounded,
                    label: 'Produk Ready',
                    value: readyProducts.toString(),
                    color: AppColors.accent),
                _StatCard(
                    icon: Icons.category_rounded,
                    label: 'Total Game',
                    value: _categories.length.toString(),
                    color: AppColors.secondary),
              ],
            ),
            const SizedBox(height: 20),

            // Chart
            if (_buildChartSections().isNotEmpty) ...[
              const Text('Revenue per Game',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withAlpha(40)),
                ),
                child: PieChart(
                  PieChartData(
                    sections: _buildChartSections(),
                    sectionsSpace: 3,
                    centerSpaceRadius: 40,
                    pieTouchData: PieTouchData(enabled: true),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Quick access
            const Text('Kelola Data',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.category_rounded,
                    label: 'Game',
                    subtitle: '${_categories.length} kategori',
                    color: AppColors.primary,
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.diamond_rounded,
                    label: 'Produk',
                    subtitle: '${_products.length} produk',
                    color: AppColors.info,
                    onTap: () => setState(() => _selectedIndex = 2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.payment_rounded,
                    label: 'Bayar',
                    subtitle: 'Payment',
                    color: AppColors.success,
                    onTap: () => setState(() => _selectedIndex = 3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.receipt_long_rounded,
                    label: 'Transaksi',
                    subtitle: '$totalTransactions trx',
                    color: AppColors.warning,
                    onTap: () => setState(() => _selectedIndex = 4),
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : _buildDashboard(),
      const AdminCategoryScreen(),
      const AdminProductScreen(),
      const AdminPaymentScreen(),
      const AdminTransactionScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        title: Text(
          ['Dashboard', 'Kelola Game', 'Kelola Produk', 'Pembayaran', 'Transaksi'][_selectedIndex],
          style: const TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded,
                color: AppColors.textSecondary),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        backgroundColor: AppColors.backgroundLight,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.category_rounded), label: 'Game'),
          BottomNavigationBarItem(
              icon: Icon(Icons.diamond_rounded), label: 'Produk'),
          BottomNavigationBarItem(
              icon: Icon(Icons.payment_rounded), label: 'Bayar'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded), label: 'Transaksi'),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value,
                    style: TextStyle(
                        color: color,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                Text(label,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard(
      {required this.icon,
      required this.label,
      required this.subtitle,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(30),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
            Text(subtitle,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}
