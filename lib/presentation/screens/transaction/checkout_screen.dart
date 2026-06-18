import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import 'invoice_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final ProductModel product;

  const CheckoutScreen({super.key, required this.product});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _apiService = ApiService();
  final _targetUserIdController = TextEditingController();
  final _targetZoneIdController = TextEditingController();

  List<PaymentMethodModel> _paymentMethods = [];
  PaymentMethodModel? _selectedPayment;
  bool _isLoading = false;
  bool _loadingPayments = true;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  @override
  void dispose() {
    _targetUserIdController.dispose();
    _targetZoneIdController.dispose();
    super.dispose();
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final result = await _apiService.getPaymentMethods();
      if (result['status'] == 200) {
        final List<dynamic> data = result['data'];
        setState(() {
          _paymentMethods =
              data.map((e) => PaymentMethodModel.fromJson(e)).toList();
        });
      }
    } catch (_) {}
    finally {
      setState(() => _loadingPayments = false);
    }
  }

  Future<void> _checkout() async {
    if (_targetUserIdController.text.trim().isEmpty) {
      Fluttertoast.showToast(
          msg: 'ID Game wajib diisi', backgroundColor: AppColors.error);
      return;
    }
    if (_selectedPayment == null) {
      Fluttertoast.showToast(
          msg: 'Pilih metode pembayaran', backgroundColor: AppColors.error);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final payload = {
        'product_id': widget.product.id,
        'payment_method_id': _selectedPayment!.id,
        'target_user_id': _targetUserIdController.text.trim(),
        if (_targetZoneIdController.text.isNotEmpty)
          'target_zone_id': _targetZoneIdController.text.trim(),
      };

      final result = await _apiService.checkout(payload);

      if (result['status'] == 201) {
        final transaction = TransactionModel.fromJson(result['data']);
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => InvoiceScreen(
              transaction: transaction,
              product: widget.product,
              paymentMethod: _selectedPayment!,
            ),
          ),
        );
      } else {
        Fluttertoast.showToast(
          msg: result['data'].toString(),
          backgroundColor: AppColors.error,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Gagal terhubung ke server',
        backgroundColor: AppColors.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double get _total =>
      widget.product.priceAsDouble +
      (_selectedPayment?.feeAsDouble ?? 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppColors.primary.withAlpha(60)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                      ),
                    ),
                    child: const Icon(
                      Icons.diamond_rounded,
                      color: AppColors.accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.product.categoryName ?? 'Game',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          widget.product.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                              widget.product.priceAsDouble),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Game ID input
            _SectionTitle(title: 'Data Akun Game', icon: Icons.person_rounded),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppColors.primary.withAlpha(40)),
              ),
              child: Column(
                children: [
                  CustomTextField(
                    hint: 'User ID Game',
                    prefixIcon: Icons.badge_outlined,
                    controller: _targetUserIdController,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    hint: 'Zone ID (jika diperlukan)',
                    prefixIcon: Icons.location_on_outlined,
                    controller: _targetZoneIdController,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Payment methods
            _SectionTitle(
                title: 'Metode Pembayaran',
                icon: Icons.payment_rounded),
            const SizedBox(height: 10),
            _loadingPayments
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary))
                : Column(
                    children: _paymentMethods
                        .map((pm) => _PaymentMethodTile(
                              method: pm,
                              isSelected: _selectedPayment?.id == pm.id,
                              onTap: () =>
                                  setState(() => _selectedPayment = pm),
                            ))
                        .toList(),
                  ),
            const SizedBox(height: 20),

            // Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppColors.primary.withAlpha(40)),
              ),
              child: Column(
                children: [
                  _SummaryRow(
                    label: 'Harga Produk',
                    value: CurrencyFormatter.format(
                        widget.product.priceAsDouble),
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: 'Biaya Pembayaran',
                    value: CurrencyFormatter.format(
                        _selectedPayment?.feeAsDouble ?? 0),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: AppColors.divider),
                  ),
                  _SummaryRow(
                    label: 'Total Pembayaran',
                    value: CurrencyFormatter.format(_total),
                    isTotal: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            GradientButton(
              text: 'Bayar Sekarang',
              onPressed: _checkout,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final PaymentMethodModel method;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withAlpha(40)
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    'Fee: ${CurrencyFormatter.format(method.feeAsDouble)}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? AppColors.primary : AppColors.textPrimary,
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
