import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/gradient_button.dart';

class AdminProductScreen extends StatefulWidget {
  const AdminProductScreen({super.key});

  @override
  State<AdminProductScreen> createState() => _AdminProductScreenState();
}

class _AdminProductScreenState extends State<AdminProductScreen> {
  final _apiService = ApiService();
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final prodResult = await _apiService.getProducts();
      final catResult = await _apiService.getCategories();

      if (prodResult['status'] == 200) {
        final List<dynamic> data = prodResult['data'];
        setState(() {
          _products = data.map((e) => ProductModel.fromJson(e)).toList();
        });
      }
      if (catResult['status'] == 200) {
        final List<dynamic> data = catResult['data'];
        _categories = data.map((e) => CategoryModel.fromJson(e)).toList();
      }
    } catch (_) {}
    finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduct(int id) async {
    final confirm = await _showConfirmDialog(
        'Hapus Produk', 'Yakin ingin menghapus produk ini?');
    if (!confirm) return;

    final result = await _apiService.deleteProduct(id);
    if (result['status'] == 200) {
      Fluttertoast.showToast(
          msg: 'Produk berhasil dihapus',
          backgroundColor: AppColors.success);
      _loadData();
    } else {
      Fluttertoast.showToast(
          msg: result['data'].toString(),
          backgroundColor: AppColors.error);
    }
  }

  Future<bool> _showConfirmDialog(String title, String content) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.cardBackground,
            title: Text(title,
                style: const TextStyle(color: AppColors.textPrimary)),
            content: Text(content,
                style: const TextStyle(color: AppColors.textSecondary)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus',
                    style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showFormDialog({ProductModel? product}) {
    final nameCtrl = TextEditingController(text: product?.name ?? '');
    final priceCtrl = TextEditingController(
        text: product?.priceAsDouble.toInt().toString() ?? '');
    final skuCtrl = TextEditingController(text: product?.sku ?? '');

    int? selectedCategoryId = product?.categoryId;
    String status = product?.status ?? 'ready';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: Text(
            product == null ? 'Tambah Produk' : 'Edit Produk',
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Category dropdown
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.backgroundLight,
                    hintText: 'Pilih Game',
                    hintStyle:
                        const TextStyle(color: AppColors.textHint),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  dropdownColor: AppColors.backgroundLight,
                  style: const TextStyle(color: AppColors.textPrimary),
                  items: _categories
                      .map((c) => DropdownMenuItem<int>(
                            value: c.id,
                            child: Text(c.name,
                                style: const TextStyle(
                                    color: AppColors.textPrimary)),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setDialogState(() => selectedCategoryId = v),
                ),
                const SizedBox(height: 12),
                _DialogTextField(controller: nameCtrl, hint: 'Nama Produk (e.g. 86 Diamond)'),
                const SizedBox(height: 12),
                _DialogTextField(
                    controller: priceCtrl,
                    hint: 'Harga (Rp)',
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                _DialogTextField(
                    controller: skuCtrl, hint: 'SKU (optional)'),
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
                        value: 'ready',
                        child: Text('Ready',
                            style:
                                TextStyle(color: AppColors.textPrimary))),
                    DropdownMenuItem(
                        value: 'empty',
                        child: Text('Empty',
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
              text: product == null ? 'Tambah' : 'Update',
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    priceCtrl.text.isEmpty ||
                    selectedCategoryId == null) {
                  Fluttertoast.showToast(
                      msg: 'Nama, harga, dan game wajib diisi',
                      backgroundColor: AppColors.error);
                  return;
                }
                setDialogState(() => isLoading = true);

                final data = {
                  'category_id': selectedCategoryId,
                  'name': nameCtrl.text.trim(),
                  'price': double.tryParse(priceCtrl.text) ?? 0,
                  if (skuCtrl.text.isNotEmpty) 'sku': skuCtrl.text.trim(),
                  'status': status,
                };

                final result = product == null
                    ? await _apiService.createProduct(data)
                    : await _apiService.updateProduct(product.id, data);

                setDialogState(() => isLoading = false);

                if (result['status'] == 200 || result['status'] == 201) {
                  Fluttertoast.showToast(
                    msg: product == null
                        ? 'Produk berhasil ditambahkan'
                        : 'Produk berhasil diupdate',
                    backgroundColor: AppColors.success,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                } else {
                  Fluttertoast.showToast(
                    msg: result['data'].toString(),
                    backgroundColor: AppColors.error,
                  );
                }
              },
              isLoading: isLoading,
              width: 100,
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
        onPressed: () => _showFormDialog(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tambah Produk',
            style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primary,
              backgroundColor: AppColors.cardBackground,
              child: _products.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada produk',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _products.length,
                      itemBuilder: (_, i) {
                        final p = _products[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppColors.primary.withAlpha(40)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    AppColors.accent.withAlpha(40),
                              ),
                              child: const Icon(
                                Icons.diamond_rounded,
                                color: AppColors.accent,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              p.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                if (p.categoryName != null)
                                  Text(
                                    p.categoryName!,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                Text(
                                  CurrencyFormatter.format(p.priceAsDouble),
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: p.status == 'ready'
                                        ? AppColors.success.withAlpha(40)
                                        : AppColors.error.withAlpha(40),
                                    borderRadius:
                                        BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    p.status.toUpperCase(),
                                    style: TextStyle(
                                      color: p.status == 'ready'
                                          ? AppColors.success
                                          : AppColors.error,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _showFormDialog(product: p),
                                  icon: const Icon(Icons.edit_rounded,
                                      color: AppColors.info, size: 20),
                                ),
                                IconButton(
                                  onPressed: () => _deleteProduct(p.id),
                                  icon: const Icon(Icons.delete_rounded,
                                      color: AppColors.error, size: 20),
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
