import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// Organic Matcha Leaf Decoration at Top-Right (Custom Painter)
class LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sageGreen.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final leafPath = Path();
    leafPath.moveTo(size.width, 0);
    leafPath.quadraticBezierTo(size.width * 0.4, size.height * 0.2, size.width * 0.3, size.height * 0.7);
    leafPath.quadraticBezierTo(size.width * 0.7, size.height * 0.9, size.width, size.height * 0.6);
    leafPath.close();

    canvas.drawPath(leafPath, paint);

    final secondLeaf = Path();
    secondLeaf.moveTo(size.width, 0);
    secondLeaf.quadraticBezierTo(size.width * 0.6, size.height * 0.4, size.width * 0.5, size.height * 0.9);
    secondLeaf.quadraticBezierTo(size.width * 0.85, size.height * 0.95, size.width, size.height * 0.8);
    secondLeaf.close();

    final lightPaint = Paint()
      ..color = AppColors.darkGreen.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    canvas.drawPath(secondLeaf, lightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// 1. LOGIN SCREEN (SCREEN 2 IN REFERENCE)
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillSample(String email, String password) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = password;
    });
  }

  Future<void> _quickLogin(String email, String password) async {
    _fillSample(email, password);

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(email, password);

    if (!mounted) return;

    if (success) {
      final role = authProvider.user?.role.toLowerCase() ?? 'customer';
      Helpers.showSuccessSnackbar(
        context,
        'Selamat datang kembali, ${authProvider.user?.name ?? ''}!',
      );

      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminProducts);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
      }
    } else {
      Helpers.showErrorSnackbar(
        context,
        authProvider.errorMessage ?? 'Gagal login instan.',
      );
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      final role = authProvider.user?.role.toLowerCase() ?? 'customer';
      Helpers.showSuccessSnackbar(
        context,
        'Selamat datang kembali, ${authProvider.user?.name ?? ''}!',
      );

      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminProducts);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
      }
    } else {
      Helpers.showErrorSnackbar(
        context,
        authProvider.errorMessage ?? 'Email atau password salah. Silakan coba lagi.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: Stack(
        children: [
          // Top-right organic leaf decoration
          Positioned(
            top: 0,
            right: 0,
            child: SizedBox(
              width: 160,
              height: 180,
              child: CustomPaint(painter: LeafPainter()),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),

                      // Centered Brand Logo
                      const BrandLogoWidget(
                        scale: 1.0,
                        subtitle: 'MATCHA & COFFEE',
                      ),
                      const SizedBox(height: 32),

                      // Welcome Text
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome Back',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Login to continue your journey.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMedium.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Email Field
                      CustomTextField(
                        controller: _emailController,
                        hintText: 'Email Address',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 14),

                      // Password Field
                      CustomTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        isPassword: true,
                        validator: (v) => Validators.validatePassword(v, minLength: 6),
                      ),
                      const SizedBox(height: 8),

                      // Forgot Password Link
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Helpers.showInfoSnackbar(context, 'Silakan hubungi administrator MATCHÉ untuk reset sandi.');
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Dark Green Pill Button: "Log In ->"
                      CustomButton(
                        text: 'Log In',
                        hasArrow: true,
                        isLoading: authProvider.isLoading,
                        onPressed: _handleLogin,
                      ),
                      const SizedBox(height: 22),

                      // "shortcut login" Divider
                      Row(
                        children: [
                          Expanded(child: Divider(color: AppColors.border, thickness: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14.0),
                            child: Text(
                              'shortcut login',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: AppColors.border, thickness: 1)),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Shortcut Pill Buttons (Customer & Admin)
                      Row(
                        children: [
                          Expanded(
                            child: _buildShortcutButton(
                              icon: Icons.local_cafe_rounded,
                              label: 'Customer',
                              iconColor: AppColors.sageGreen,
                              isLoading: authProvider.isLoading,
                              onTap: () => _quickLogin('customer@gmail.com', 'Customer@Matche2026'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _buildShortcutButton(
                              icon: Icons.admin_panel_settings_rounded,
                              label: 'Admin',
                              iconColor: AppColors.darkGreen,
                              isLoading: authProvider.isLoading,
                              onTap: () => _quickLogin('admin@gmail.com', 'Admin@Matche2026'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),

                      // Register Navigation Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account? ",
                            style: TextStyle(fontSize: 13, color: AppColors.textMedium),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutButton({
    required IconData icon,
    required String label,
    required Color iconColor,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 2. REGISTER SCREEN (SCREEN 3 IN REFERENCE)
// ==========================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  bool _agreeToTerms = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _selectedImage = picked;
        });
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackbar(context, 'Gagal memilih gambar: $e');
      }
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeToTerms) {
      Helpers.showErrorSnackbar(context, 'Anda harus menyetujui Terms & Conditions.');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      photo: _selectedImage,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackbar(context, 'Pendaftaran berhasil! Selamat datang di MATCHÉ.');
      Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
    } else {
      Helpers.showErrorSnackbar(
        context,
        authProvider.errorMessage ?? 'Pendaftaran gagal. Periksa kembali data Anda.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: Stack(
        children: [
          // Top-right organic leaf decoration
          Positioned(
            top: 0,
            right: 0,
            child: SizedBox(
              width: 160,
              height: 180,
              child: CustomPaint(painter: LeafPainter()),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 6),

                      // Centered Brand Logo
                      const BrandLogoWidget(
                        scale: 1.0,
                        subtitle: 'MATCHA & COFFEE',
                      ),
                      const SizedBox(height: 24),

                      // Create Account Title
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Join MATCHÉ and enjoy more.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMedium.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Optional Avatar Picker (Compact & Clean)
                      GestureDetector(
                        onTap: _pickImage,
                        child: Stack(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.cream,
                                border: Border.all(color: AppColors.border, width: 1.5),
                              ),
                              child: _selectedImage != null
                                  ? ClipOval(
                                      child: Image.network(
                                        _selectedImage!.path,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => const Icon(
                                          Icons.person,
                                          size: 38,
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person_outline_rounded,
                                      size: 36,
                                      color: AppColors.darkGreen,
                                    ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: AppColors.darkGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Full Name Field
                      CustomTextField(
                        controller: _nameController,
                        hintText: 'Full Name',
                        prefixIcon: Icons.person_outline_rounded,
                        validator: Validators.validateName,
                      ),
                      const SizedBox(height: 12),

                      // Email Field
                      CustomTextField(
                        controller: _emailController,
                        hintText: 'Email Address',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 12),

                      // Password Field
                      CustomTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        isPassword: true,
                        validator: (v) => Validators.validatePassword(v, minLength: 6),
                      ),
                      const SizedBox(height: 12),

                      // Confirm Password Field
                      CustomTextField(
                        controller: _confirmPasswordController,
                        hintText: 'Confirm Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        isPassword: true,
                        validator: (v) => Validators.validateConfirmPassword(v, _passwordController.text),
                      ),
                      const SizedBox(height: 14),

                      // Terms & Conditions Checkbox
                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _agreeToTerms,
                              activeColor: AppColors.darkGreen,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              onChanged: (val) {
                                setState(() {
                                  _agreeToTerms = val ?? true;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(fontSize: 12, color: AppColors.textMedium),
                                children: [
                                  TextSpan(text: 'I agree to the '),
                                  TextSpan(
                                    text: 'Terms & Conditions',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Dark Green Pill Button: "Register ->"
                      CustomButton(
                        text: 'Register',
                        hasArrow: true,
                        isLoading: authProvider.isLoading,
                        onPressed: _handleRegister,
                      ),
                      const SizedBox(height: 20),

                      // Back to Login Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(fontSize: 13, color: AppColors.textMedium),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
