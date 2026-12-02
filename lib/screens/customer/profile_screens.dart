import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// ==========================================
// 1. PROFILE SCREEN (SCREEN 10 IN REFERENCE)
// ==========================================
class ProfileScreen extends StatefulWidget {
  final bool isEmbedded;
  const ProfileScreen({super.key, this.isEmbedded = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _changePhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (picked != null && mounted) {
        Helpers.showSuccessSnackbar(context, 'Mengunggah foto profil...');
        final success = await context.read<AuthProvider>().updatePhoto(picked);
        if (mounted) {
          if (success) {
            Helpers.showSuccessSnackbar(context, 'Foto profil berhasil diperbarui.');
          } else {
            Helpers.showErrorSnackbar(context, 'Gagal mengunggah foto profil.');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackbar(context, 'Gagal memilih foto: $e');
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await Helpers.showConfirmDialog(
      context,
      title: 'Konfirmasi Logout',
      message: 'Apakah Anda yakin ingin keluar dari akun MATCHÉ?',
      confirmText: 'Keluar',
      isDestructive: true,
    );

    if (confirm && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Curved Dark Green Header (Screen 10 Reference)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.forestDark,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                  child: Column(
                    children: [
                      // Settings Gear Icon on Top Right
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            Helpers.showInfoSnackbar(context, 'MATCHÉ Mobile App v1.0.0');
                          },
                          child: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Circular Avatar with Gold/Cream Border Ring
                      Stack(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.cream,
                              border: Border.all(color: AppColors.gold, width: 2.5),
                              image: user?.photoUrl != null && user!.photoUrl!.isNotEmpty
                                  ? DecorationImage(
                                      image: CachedNetworkImageProvider(user.photoUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: user?.photoUrl == null || user!.photoUrl!.isEmpty
                                ? const Icon(Icons.person, size: 48, color: AppColors.darkGreen)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _changePhoto,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.darkGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // User Name (White bold)
                      Text(
                        user?.name ?? 'Customer MATCHÉ',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),

                      // User Email
                      Text(
                        user?.email ?? 'customer@gmail.com',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Pill Role Badge ("Customer" / "Administrator")
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          user?.isAdmin == true ? 'Administrator' : 'Customer',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Profile Options Menu (Screen 10 Reference)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildMenuTile(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.customerEditProfile),
                  ),
                  _buildMenuTile(
                    icon: Icons.location_on_outlined,
                    title: 'Alamat Saya',
                    onTap: () {
                      Helpers.showInfoSnackbar(context, 'Alamat utama: Jl. Melati No.123, Depok');
                    },
                  ),
                  _buildMenuTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Riwayat Pesanan',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.customerOrderHistory),
                  ),
                  _buildMenuTile(
                    icon: Icons.credit_card_outlined,
                    title: 'Metode Pembayaran',
                    onTap: () {
                      Helpers.showInfoSnackbar(context, 'Mendukung Transfer Bank, E-Wallet, QRIS, & COD.');
                    },
                  ),
                  _buildMenuTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifikasi',
                    onTap: () {
                      Helpers.showInfoSnackbar(context, 'Pengingat pesanan aktif.');
                    },
                  ),
                  _buildMenuTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Bantuan',
                    onTap: () {
                      Helpers.showInfoSnackbar(context, 'Bantuan WhatsApp: 0812-3456-7890');
                    },
                  ),
                  _buildMenuTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Tentang MATCHÉ',
                    onTap: () {
                      Helpers.showInfoSnackbar(context, 'MATCHÉ — Uji Level RPL SMK TB 2026/2027');
                    },
                  ),

                  if (user?.isAdmin == true)
                    _buildMenuTile(
                      icon: Icons.admin_panel_settings_outlined,
                      title: 'Panel Dashboard Admin',
                      iconColor: AppColors.darkGreen,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.adminProducts),
                    ),

                  const SizedBox(height: 18),

                  // Red Logout Button
                  GestureDetector(
                    onTap: _handleLogout,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0EBE2), width: 0.8)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        leading: Icon(
          icon,
          color: iconColor ?? AppColors.textDark,
          size: 21,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textLight,
          size: 20,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// 2. EDIT PROFILE SCREEN
// ==========================================
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.updateProfile(
      _nameController.text.trim(),
      _emailController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackbar(context, 'Profil berhasil diperbarui!');
      Navigator.pop(context);
    } else {
      Helpers.showErrorSnackbar(
        context,
        authProvider.errorMessage ?? 'Gagal memperbarui profil.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Perbarui Data Diri',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pastikan data kontak dan nama Anda tetap aktif.',
                style: TextStyle(fontSize: 13, color: AppColors.textMedium),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                controller: _nameController,
                label: 'Full Name',
                hintText: 'Nama lengkap Anda',
                prefixIcon: Icons.person_outline_rounded,
                validator: Validators.validateName,
              ),
              const SizedBox(height: 18),
              CustomTextField(
                controller: _emailController,
                label: 'Email Address',
                hintText: 'nama@example.com',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Simpan Perubahan',
                isLoading: authProvider.isLoading,
                onPressed: _handleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
