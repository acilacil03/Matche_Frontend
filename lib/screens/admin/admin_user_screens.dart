import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../services/api_services.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// 1. USER MANAGEMENT SCREEN (ADMIN)

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final ProfileService _profileService = ProfileService();
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final list = await _profileService.getUsers();
      setState(() {
        _users = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    final query = _searchController.text.trim().toLowerCase();
    final filteredUsers = _users.where((u) {
      return query.isEmpty ||
          u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      drawer: _buildAdminDrawer(context, user),
      appBar: AppBar(
        title: const Text('Kelola Pengguna'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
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
                    hintText: 'Cari pengguna berdasarkan nama atau email...',
                    hintStyle: TextStyle(fontSize: 12, color: AppColors.textLight),
                    prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.textMedium),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),

            // User List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.darkGreen,
                onRefresh: _fetchUsers,
                child: Builder(
                  builder: (context) {
                    if (_isLoading) {
                      return const LoadingWidget(message: 'Memuat data pengguna...');
                    }

                    if (_error != null) {
                      return EmptyState(
                        icon: Icons.error_outline_rounded,
                        title: 'Gagal Memuat Pengguna',
                        subtitle: _error,
                        actionText: 'Coba Lagi',
                        onAction: _fetchUsers,
                      );
                    }

                    if (filteredUsers.isEmpty) {
                      return const EmptyState(
                        icon: Icons.people_outline_rounded,
                        title: 'Tidak Ada Pengguna',
                        subtitle: 'Belum ada akun yang sesuai dengan pencarian.',
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        final u = filteredUsers[index];
                        final isAdmin = u.isAdmin;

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
                              onTap: () => _showUserDetailModal(context, u),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    // Avatar
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.cream,
                                        border: Border.all(
                                          color: isAdmin ? AppColors.goldAccent : AppColors.border,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: u.photoUrl != null && u.photoUrl!.isNotEmpty
                                            ? CachedNetworkImage(
                                                imageUrl: u.photoUrl!,
                                                fit: BoxFit.cover,
                                                placeholder: (c, url) => Container(color: AppColors.cream),
                                                errorWidget: (c, url, err) => const Icon(
                                                  Icons.person_rounded,
                                                  color: AppColors.darkGreen,
                                                  size: 22,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.person_rounded,
                                                color: AppColors.darkGreen,
                                                size: 22,
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),

                                    // Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            u.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            u.email,
                                            style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Bergabung: ${Helpers.formatDate(u.createdAt)}',
                                            style: const TextStyle(fontSize: 10.5, color: AppColors.textLight),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Role Pill
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isAdmin
                                            ? AppColors.darkGreen
                                            : AppColors.sageGreen.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isAdmin ? 'Admin' : 'Customer',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isAdmin ? Colors.white : AppColors.darkGreen,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.textLight,
                                      size: 18,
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

  void _showUserDetailModal(BuildContext context, UserModel u) {
    final isAdmin = u.isAdmin;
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
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Detail Pengguna',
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
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cream,
                  border: Border.all(
                    color: isAdmin ? AppColors.goldAccent : AppColors.darkGreen,
                    width: 3,
                  ),
                ),
                child: ClipOval(
                  child: u.photoUrl != null && u.photoUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: u.photoUrl!,
                          fit: BoxFit.cover,
                          placeholder: (c, url) => Container(color: AppColors.cream),
                          errorWidget: (c, url, err) => const Icon(
                            Icons.person_rounded,
                            color: AppColors.darkGreen,
                            size: 46,
                          ),
                        )
                      : const Icon(
                          Icons.person_rounded,
                          color: AppColors.darkGreen,
                          size: 46,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              u.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              u.email,
              style: const TextStyle(fontSize: 13.5, color: AppColors.textMedium),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isAdmin ? AppColors.darkGreen : AppColors.sageGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isAdmin ? 'ADMINISTRATOR' : 'CUSTOMER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isAdmin ? Colors.white : AppColors.darkGreen,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.offWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildDetailRow('User ID', '#${u.id}'),
                  const Divider(color: AppColors.border, height: 20),
                  _buildDetailRow('Hak Akses', isAdmin ? 'Administrator' : 'Customer'),
                  const Divider(color: AppColors.border, height: 20),
                  _buildDetailRow('Tanggal Terdaftar', Helpers.formatDate(u.createdAt)),
                  const Divider(color: AppColors.border, height: 20),
                  _buildDetailRow('Status Akun', 'Aktif', valueColor: AppColors.success),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Tutup',
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: AppColors.textMedium),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textDark,
          ),
        ),
      ],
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
              isSelected: false,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, AppRoutes.adminCategories);
              },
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
              isSelected: true, // Active on this screen!
              onTap: () => Navigator.pop(context),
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
// 2. ADMIN PROFILE SCREEN
// ==========================================
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (picked != null && context.mounted) {
        Helpers.showSuccessSnackbar(context, 'Mengunggah foto profil...');
        final success = await context.read<AuthProvider>().updatePhoto(picked);
        if (context.mounted) {
          if (success) {
            Helpers.showSuccessSnackbar(context, 'Foto profil admin berhasil diperbarui.');
          } else {
            Helpers.showErrorSnackbar(context, 'Gagal mengunggah foto profil.');
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        Helpers.showErrorSnackbar(context, 'Gagal memilih foto: $e');
      }
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirm = await Helpers.showConfirmDialog(
      context,
      title: 'Logout Admin',
      message: 'Apakah Anda yakin ingin keluar dari sesi Administrator?',
      confirmText: 'Keluar',
      confirmColor: AppColors.error,
    );

    if (confirm && context.mounted) {
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Profil Administrator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            // Admin Profile Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [ 
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.cream,
                          border: Border.all(color: AppColors.goldAccent, width: 2),
                        ),
                        child: ClipOval(
                          child: user?.photoUrl != null && user!.photoUrl!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: user.photoUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (c, url) => Container(color: AppColors.cream),
                                  errorWidget: (c, url, err) => const Icon(
                                    Icons.admin_panel_settings_rounded,
                                    size: 44,
                                    color: AppColors.darkGreen,
                                  ),
                                )
                              : const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  size: 44,
                                  color: AppColors.darkGreen,
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _changePhoto(context),
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: const BoxDecoration(
                              color: AppColors.darkGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.name ?? 'Admin MATCHÉ',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'admin@gmail.com',
                    style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                  ),
                  // Badge "HAK AKSES: ADMINISTRATOR" sudah dihapus
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Navigation Options
            _buildOption(
              context,
              icon: Icons.edit_outlined,
              title: 'Edit Informasi Profil',
              subtitle: 'Ubah nama dan info akun admin',
              onTap: () => Navigator.pushNamed(context, AppRoutes.customerEditProfile),
            ),
            _buildOption(
              context,
              icon: Icons.storefront_outlined,
              title: 'Lihat Tampilan Customer',
              subtitle: 'Cek katalog menu & UI pemesanan',
              onTap: () => Navigator.pushNamed(context, AppRoutes.customerHome),
            ),
            const SizedBox(height: 12),

            // Logout Tile
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                ),
                title: const Text(
                  'Keluar dari Akun Admin',
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.error, fontSize: 13.5),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.error, size: 20),
                onTap: () => _handleLogout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.cream, shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.darkGreen, size: 18),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.textDark)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textMedium)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight, size: 20),
        onTap: onTap,
      ),
    );
  }
}