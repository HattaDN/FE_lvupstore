import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/category_model.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/gradient_button.dart';

class AdminCategoryScreen extends StatefulWidget {
  const AdminCategoryScreen({super.key});

  @override
  State<AdminCategoryScreen> createState() => _AdminCategoryScreenState();
}

class _AdminCategoryScreenState extends State<AdminCategoryScreen> {
  final _apiService = ApiService();
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.getCategories();
      if (result['status'] == 200) {
        final List<dynamic> data = result['data'];
        setState(() {
          _categories = data.map((e) => CategoryModel.fromJson(e)).toList();
        });
      }
    } catch (_) {}
    finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteCategory(int id) async {
    final confirm = await _showConfirmDialog('Hapus Game', 'Yakin ingin menghapus game ini?');
    if (!confirm) return;

    final result = await _apiService.deleteCategory(id);
    if (result['status'] == 200) {
      Fluttertoast.showToast(
          msg: 'Game berhasil dihapus', backgroundColor: AppColors.success);
      _loadCategories();
    } else {
      Fluttertoast.showToast(
          msg: result['data'].toString(), backgroundColor: AppColors.error);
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

  void _showFormDialog({CategoryModel? category}) {
    final nameCtrl =
        TextEditingController(text: category?.name ?? '');
    final devCtrl =
        TextEditingController(text: category?.developer ?? '');
    String status = category?.status ?? 'active';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: Text(
            category == null ? 'Tambah Game' : 'Edit Game',
            style: const TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogTextField(controller: nameCtrl, hint: 'Nama Game'),
                const SizedBox(height: 12),
                _DialogTextField(
                    controller: devCtrl,
                    hint: 'Developer (optional)'),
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
                    hintText: 'Status',
                    hintStyle: const TextStyle(color: AppColors.textHint),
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
                  onChanged: (v) => setDialogState(() => status = v!),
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
              text: category == null ? 'Tambah' : 'Update',
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  Fluttertoast.showToast(
                      msg: 'Nama game wajib diisi',
                      backgroundColor: AppColors.error);
                  return;
                }
                setDialogState(() => isLoading = true);

                final data = {
                  'name': nameCtrl.text.trim(),
                  if (devCtrl.text.isNotEmpty)
                    'developer': devCtrl.text.trim(),
                  'status': status,
                };

                final result = category == null
                    ? await _apiService.createCategory(data)
                    : await _apiService.updateCategory(category.id, data);

                setDialogState(() => isLoading = false);

                if (result['status'] == 200 || result['status'] == 201) {
                  Fluttertoast.showToast(
                    msg: category == null
                        ? 'Game berhasil ditambahkan'
                        : 'Game berhasil diupdate',
                    backgroundColor: AppColors.success,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadCategories();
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
        label: const Text('Tambah Game',
            style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadCategories,
              color: AppColors.primary,
              backgroundColor: AppColors.cardBackground,
              child: _categories.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada game',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: _categories.length,
                      itemBuilder: (_, i) {
                        final cat = _categories[i];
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
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primaryDark
                                  ],
                                ),
                              ),
                              child: const Icon(
                                Icons.gamepad_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              cat.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (cat.developer != null)
                                  Text(
                                    cat.developer!,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: cat.status == 'active'
                                        ? AppColors.success.withAlpha(40)
                                        : AppColors.error.withAlpha(40),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    cat.status.toUpperCase(),
                                    style: TextStyle(
                                      color: cat.status == 'active'
                                          ? AppColors.success
                                          : AppColors.error,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      _showFormDialog(category: cat),
                                  icon: const Icon(Icons.edit_rounded,
                                      color: AppColors.info, size: 20),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _deleteCategory(cat.id),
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

  const _DialogTextField(
      {required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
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
