import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/gradient_button.dart';

class AdminPaymentScreen extends StatefulWidget {
  const AdminPaymentScreen({super.key});

  @override
  State<AdminPaymentScreen> createState() => _AdminPaymentScreenState();
}

class _AdminPaymentScreenState extends State<AdminPaymentScreen> {
  final _apiService = ApiService();
  List<PaymentMethodModel> _methods = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMethods();
  }

  Future<void> _loadMethods() async {
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.getPaymentMethodsAdmin();
      if (result['status'] == 200) {
        final List<dynamic> data = result['data'];
        setState(() {
          _methods =
              data.map((e) => PaymentMethodModel.fromJson(e)).toList();
        });
      }
    } catch (_) {}
    finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final feeCtrl = TextEditingController();
    String status = 'active';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: const Text(
            'Tambah Metode Pembayaran',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogTextField(
                    controller: nameCtrl,
                    hint: 'Nama (e.g. GoPay)'),
                const SizedBox(height: 12),
                _DialogTextField(
                    controller: codeCtrl,
                    hint: 'Kode (e.g. GOPAY)'),
                const SizedBox(height: 12),
                _DialogTextField(
                  controller: feeCtrl,
                  hint: 'Biaya tambahan (Rp)',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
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
                  items: const [
                    DropdownMenuItem(
                        value: 'active',
                        child: Text('Active',
                            style:
                                TextStyle(color: AppColors.textPrimary))),
                    DropdownMenuItem(
                        value: 'inactive',
                        child: Text('Inactive',
                            style:
                                TextStyle(color: AppColors.textPrimary))),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => status = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
            GradientButton(
              text: 'Tambah',
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    codeCtrl.text.trim().isEmpty) {
                  Fluttertoast.showToast(
                      msg: 'Nama dan kode wajib diisi',
                      backgroundColor: AppColors.error);
                  return;
                }
                setDialogState(() => isLoading = true);

                final data = {
                  'name': nameCtrl.text.trim(),
                  'code': codeCtrl.text.trim().toUpperCase(),
                  if (feeCtrl.text.isNotEmpty)
                    'fee': double.tryParse(feeCtrl.text) ?? 0,
                  'status': status,
                };

                final result = await _apiService.createPaymentMethod(data);
                setDialogState(() => isLoading = false);

                if (result['status'] == 201) {
                  Fluttertoast.showToast(
                    msg: 'Metode pembayaran berhasil ditambahkan',
                    backgroundColor: AppColors.success,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadMethods();
                } else {
                  Fluttertoast.showToast(
                    msg: result['data'].toString(),
                    backgroundColor: AppColors.error,
                  );
                }
              },
              isLoading: isLoading,
              width: 90,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tambah Metode',
            style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadMethods,
              color: AppColors.primary,
              backgroundColor: AppColors.cardBackground,
              child: _methods.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada metode pembayaran',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _methods.length,
                      itemBuilder: (_, i) {
                        final m = _methods[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppColors.primary.withAlpha(40)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.success,
                                    Color(0xFF20BF6B),
                                  ],
                                ),
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              m.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kode: ${m.code}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  'Fee: ${CurrencyFormatter.format(m.feeAsDouble)}',
                                  style: const TextStyle(
                                    color: AppColors.info,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: m.status == 'active'
                                    ? AppColors.success.withAlpha(40)
                                    : AppColors.error.withAlpha(40),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                m.status.toUpperCase(),
                                style: TextStyle(
                                  color: m.status == 'active'
                                      ? AppColors.success
                                      : AppColors.error,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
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

class _DialogTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;

  const _DialogTextField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
