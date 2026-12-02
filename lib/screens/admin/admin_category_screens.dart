import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// ==========================================
// 1. CATEGORY MANAGEMENT SCREEN (ADMIN)
// ==========================================
class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().fetchCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete(CategoryModel category) async {
    final confirm = await Helpers.showConfirmDialog(
      context,
      title: 'Hapus Kategori?',
      message: 'Apakah Anda yakin ingin menghapus kategori "${category.name}"? Produk yang terkait mungkin terpengaruh.',
      confirmText: 'Hapus',
      confirmColor: AppColors.error,
    );

    if (confirm && mounted) {
      final success = await context.read<CategoryProvider>().deleteCategory(category.id);
      if (mounted) {
        if (success) {
          Helpers.showSuccessSnackbar(context, 'Kategori "${category.name}" berhasil dihapus.');
        } else {
          Helpers.showErrorSnackbar(context, 'Gagal menghapus kategori.');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final user = context.watch<AuthProvider>().user;

    final query = _searchController.text.trim().toLowerCase();
    final filteredCategories = categoryProvider.categories.where((cat) {
      return query.isEmpty ||
          cat.name.toLowerCase().contains(query) ||
          (cat.description ?? '').toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      drawer: _buildAdminDrawer(context, user),
      appBar: AppBar(
        title: const Text('Kelola Kategori'),
        actions: [
          // Tambah Kategori Button Pill (Screen 12 style)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Tambah Kategori', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddCategory),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(21),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textDark),
                  decoration: const InputDecoration(
                    hintText: 'Cari kategori...',
                    hintStyle: TextStyle(fontSize: 12, color: AppColors.textLight),
                    prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.textMedium),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),

            // Category List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.darkGreen,
                onRefresh: () async => categoryProvider.fetchCategories(),
                child: Builder(
                  builder: (context) {
                    if (categoryProvider.isLoading && categoryProvider.categories.isEmpty) {
                      return const LoadingWidget(message: 'Memuat kategori...');
                    }

                    if (filteredCategories.isEmpty) {
                      return EmptyState(
                        icon: Icons.category_outlined,
                        title: 'Belum Ada Kategori',
                        subtitle: 'Tambahkan kategori minuman (Matcha, Coffee, Snack, dll.)',
                        actionText: 'Tambah Kategori',
                        onAction: () => Navigator.pushNamed(context, AppRoutes.adminAddCategory),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      itemCount: filteredCategories.length,
                      itemBuilder: (context, index) {
                        final category = filteredCategories[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showCategoryDetailModal(context, category),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    // Number
                                    SizedBox(
                                      width: 24,
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textLight,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Icon Box
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: AppColors.cream,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.folder_open_rounded, color: AppColors.darkGreen, size: 22),
                                    ),
                                    const SizedBox(width: 14),

                                    // Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            category.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          if (category.description != null && category.description!.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              category.description!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 11.5, color: AppColors.textMedium),
                                            ),
                                          ],
                                          const SizedBox(height: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.sageGreen.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${category.productCount} Produk',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                color: AppColors.darkGreen,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Action Buttons (Edit & Delete)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, color: AppColors.sageGreen, size: 19),
                                          tooltip: 'Edit Kategori',
                                          onPressed: () {
                                            Navigator.pushNamed(
                                              context,
                                              AppRoutes.adminEditCategory,
                                              arguments: category,
                                            );
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 19),
                                          tooltip: 'Hapus Kategori',
                                          onPressed: () => _handleDelete(category),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryDetailModal(BuildContext context, CategoryModel category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Detail Kategori',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.folder_open_rounded,
                  size: 38,
                  color: AppColors.darkGreen,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                category.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.sageGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${category.productCount} Produk Terkait',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Deskripsi Kategori',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.offWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                category.description != null && category.description!.isNotEmpty
                    ? category.description!
                    : 'Tidak ada deskripsi untuk kategori ini.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMedium,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Kategori'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkGreen,
                      side: const BorderSide(color: AppColors.darkGreen),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.adminEditCategory,
                        arguments: category,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Tutup',
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ADMIN DRAWER SIDEBAR (MATCHES SCREEN 11-13)
  // ==========================================
  Widget _buildAdminDrawer(BuildContext context, UserModel? user) {
    return Drawer(
      backgroundColor: AppColors.forestDark,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Row(
                children: [
                  const Icon(Icons.eco_rounded, color: AppColors.cream, size: 26),
                  const SizedBox(width: 8),
                  Text(
                    'MATCHÉ',
                    style: AppTheme.brandFont(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24),
            const SizedBox(height: 8),

            _buildDrawerTile(
              icon: Icons.dashboard_outlined,
              title: 'Dashboard',
              isSelected: false,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, AppRoutes.adminProducts);
              },
            ),
            _buildDrawerTile(
              icon: Icons.inventory_2_outlined,
              title: 'Produk',
              isSelected: false,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, AppRoutes.adminProducts);
              },
            ),
            _buildDrawerTile(
              icon: Icons.category_outlined,
              title: 'Kategori',
              isSelected: true, // Active on this screen!
              onTap: () => Navigator.pop(context),
            ),
            _buildDrawerTile(
              icon: Icons.receipt_long_outlined,
              title: 'Pesanan',
              isSelected: false,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, AppRoutes.adminOrders);
              },
            ),
            _buildDrawerTile(
              icon: Icons.people_outline_rounded,
              title: 'Pengguna',
              isSelected: false,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, AppRoutes.adminUsers);
              },
            ),
            _buildDrawerTile(
              icon: Icons.storefront_outlined,
              title: 'Lihat Tampilan Customer',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.customerHome);
              },
            ),
            const Divider(color: Colors.white24, height: 28),
            _buildDrawerTile(
              icon: Icons.person_outline_rounded,
              title: 'Profil Admin',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.adminProfile);
              },
            ),
            _buildDrawerTile(
              icon: Icons.logout_rounded,
              title: 'Logout',
              iconColor: const Color(0xFFEF9A9A),
              textColor: const Color(0xFFEF9A9A),
              onTap: () async {
                final confirm = await Helpers.showConfirmDialog(
                  context,
                  title: 'Logout Admin',
                  message: 'Apakah Anda yakin ingin keluar dari sesi Admin?',
                  confirmText: 'Logout',
                  confirmColor: AppColors.error,
                );
                if (confirm && context.mounted) {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    bool isSelected = false,
    Color? iconColor,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.sageGreen.withValues(alpha: 0.25) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        dense: true,
        leading: Icon(
          icon,
          color: iconColor ?? (isSelected ? AppColors.cream : Colors.white70),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: textColor ?? (isSelected ? Colors.white : Colors.white70),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// 2. ADD CATEGORY SCREEN
// ==========================================
class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({super.key});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final categoryProvider = context.read<CategoryProvider>();
    final success = await categoryProvider.createCategory(
      _nameController.text.trim(),
      _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackbar(context, 'Kategori "${_nameController.text}" berhasil ditambahkan!');
      Navigator.pop(context);
    } else {
      Helpers.showErrorSnackbar(
        context,
        categoryProvider.errorMessage ?? 'Gagal menambahkan kategori.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Tambah Kategori'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Kategori Minuman',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tambahkan kategori seperti Matcha, Coffee, Non Coffee, atau Snack.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textMedium),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nama Kategori',
                      hintText: 'Contoh: Signature Matcha',
                      prefixIcon: Icons.category_outlined,
                      validator: (val) => Validators.required(val, 'Nama kategori wajib diisi'),
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      controller: _descController,
                      label: 'Deskripsi Kategori (Opsional)',
                      hintText: 'Deskripsi singkat mengenai jenis produk ini...',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Simpan Kategori',
                hasArrow: true,
                isLoading: categoryProvider.isLoading,
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. EDIT CATEGORY SCREEN
// ==========================================
class EditCategoryScreen extends StatefulWidget {
  final CategoryModel category;
  const EditCategoryScreen({super.key, required this.category});

  @override
  State<EditCategoryScreen> createState() => _EditCategoryScreenState();
}

class _EditCategoryScreenState extends State<EditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category.name);
    _descController = TextEditingController(text: widget.category.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    final categoryProvider = context.read<CategoryProvider>();
    final success = await categoryProvider.updateCategory(
      widget.category.id,
      _nameController.text.trim(),
      _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackbar(context, 'Kategori berhasil diperbarui!');
      Navigator.pop(context);
    } else {
      Helpers.showErrorSnackbar(
        context,
        categoryProvider.errorMessage ?? 'Gagal memperbarui kategori.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Edit Kategori'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Perbarui Data Kategori',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nama Kategori',
                      hintText: 'Nama kategori',
                      prefixIcon: Icons.category_outlined,
                      validator: (val) => Validators.required(val, 'Nama kategori wajib diisi'),
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      controller: _descController,
                      label: 'Deskripsi Kategori',
                      hintText: 'Deskripsi singkat...',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Simpan Perubahan',
                hasArrow: true,
                isLoading: categoryProvider.isLoading,
                onPressed: _handleUpdate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
