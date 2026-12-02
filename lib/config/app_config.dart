import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ==========================================
// 1. APP COLORS (MATCHÉ PREMIUM PALETTE)
// ==========================================
class AppColors {
  // Primary Forest & Sage Green
  static const Color darkGreen = Color(0xFF1E3A2F);       // Deep Forest Matcha Green
  static const Color forestDark = Color(0xFF162E22);      // Rich Dark Roast / Background
  static const Color sageGreen = Color(0xFF4E7259);       // Elegant Muted Sage
  static const Color lightSage = Color(0xFF8FA892);       // Soft Sage Accent
  static const Color sageTint = Color(0xFFE8EFEA);        // Very Soft Sage Background Tint

  // Warm Cream & Ivory Surfaces
  static const Color cream = Color(0xFFF2ECE1);           // Warm Artisanal Cream
  static const Color offWhite = Color(0xFFFAF7F2);        // Quiet Japanese Washi Ivory (Page BG)
  static const Color surface = Colors.white;              // Crisp Card Surface
  static const Color warmSand = Color(0xFFECE7DE);        // Subtle Divider & Border
  static const Color inputFill = Color(0xFFF6F3ED);       // Form Input Background

  // Hairline & Subtle Borders
  static const Color border = Color(0xFFE8E3D8);          // Clean Hairline Border
  static const Color borderSubtle = Color(0xFFF0EBE2);    // Very Soft Border

  // Typography Palette
  static const Color textDark = Color(0xFF1A201C);        // Charcoal Slate Black
  static const Color textMedium = Color(0xFF6B756E);      // Refined Body Grey
  static const Color textLight = Color(0xFF9BA39D);       // Secondary Caption Grey
  static const Color textWhite = Colors.white;            // Pure White Text
  static const Color gold = Color(0xFFD4A373);             // Warm Amber / Star Rating
  static const Color goldAccent = Color(0xFFD4A373);       // Gold Accent

  // Status & Utility Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color successBg = Color(0xFFE8F5E9);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorBg = Color(0xFFFFEBEE);
  static const Color warning = Color(0xFFE65100);
  static const Color warningBg = Color(0xFFFFF3E0);
  static const Color info = Color(0xFF1976D2);
  static const Color infoBg = Color(0xFFE3F2FD);
  static const Color cardShadow = Color(0x06000000);      // Ultra Soft Shadow
}

// ==========================================
// 2. API CONFIGURATION
// ==========================================
class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String productionBaseUrl = 'https://matchebackend.vercel.app/api';

  static String get defaultBaseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (kIsWeb) {
      return kReleaseMode ? productionBaseUrl : 'http://localhost:3000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  static String baseUrl = defaultBaseUrl;

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Products
  static const String products = '/products';
  static String productDetail(int id) => '/products/$id';

  // Categories
  static const String categories = '/categories';
  static String categoryDetail(int id) => '/categories/$id';

  // Orders
  static const String orders = '/orders';
  static const String myOrders = '/orders/my';
  static String orderDetail(int id) => '/orders/$id';
  static String updateOrderStatus(int id) => '/orders/$id/status';

  // Profile
  static const String profile = '/profile';
  static const String updatePhoto = '/profile/photo';

  // Users
  static const String users = '/users';
}

// ==========================================
// 3. APP ROUTES
// ==========================================
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';

  // Customer
  static const String customerHome = '/customer/home';
  static const String customerMenu = '/customer/menu';
  static const String customerDetailProduct = '/customer/product/detail';
  static const String customerCart = '/customer/cart';
  static const String customerCheckout = '/customer/checkout';
  static const String customerOrderHistory = '/customer/order/history';
  static const String customerOrderDetail = '/customer/order/detail';
  static const String customerProfile = '/customer/profile';
  static const String customerEditProfile = '/customer/profile/edit';

  // Admin
  static const String adminProducts = '/admin/products';
  static const String adminAddProduct = '/admin/products/add';
  static const String adminEditProduct = '/admin/products/edit';
  static const String adminCategories = '/admin/categories';
  static const String adminAddCategory = '/admin/categories/add';
  static const String adminEditCategory = '/admin/categories/edit';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetail = '/admin/orders/detail';
  static const String adminUsers = '/admin/users';
  static const String adminProfile = '/admin/profile';
}

// ==========================================
// 4. APP THEME
// ==========================================
class AppTheme {
  static TextStyle brandFont({
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.darkGreen,
    double letterSpacing = 2.0,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.offWhite,
      primaryColor: AppColors.darkGreen,
      colorScheme: const ColorScheme.light(
        primary: AppColors.darkGreen,
        secondary: AppColors.sageGreen,
        surface: AppColors.offWhite,
        error: AppColors.error,
        onPrimary: AppColors.textWhite,
        onSecondary: AppColors.textWhite,
        onSurface: AppColors.textDark,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(
          color: AppColors.textDark,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: AppColors.textDark,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: AppColors.textDark,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: AppColors.textDark,
          fontSize: 14.5,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: AppColors.textMedium,
          fontSize: 13,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: AppColors.textLight,
          fontSize: 11.5,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.offWhite,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.textDark,
          fontSize: 16.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: AppColors.textWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // Pill Button
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textDark,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // Pill Button
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.textLight,
          fontSize: 13.5,
        ),
      ),
    );
  }
}
