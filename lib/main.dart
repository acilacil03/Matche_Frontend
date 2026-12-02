import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'models/models.dart';
import 'providers/app_providers.dart';
import 'screens/admin/admin_category_screens.dart';
import 'screens/admin/admin_order_screens.dart';
import 'screens/admin/admin_product_screens.dart';
import 'screens/admin/admin_user_screens.dart';
import 'screens/auth/auth_screens.dart';
import 'screens/customer/cart_screens.dart';
import 'screens/customer/detail_product_screen.dart';
import 'screens/customer/home_screen.dart';
import 'screens/customer/menu_screen.dart';
import 'screens/customer/order_screens.dart';
import 'screens/customer/profile_screens.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MatcheApp());
}

class MatcheApp extends StatelessWidget {
  const MatcheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'MATCHÉ — Matcha & Coffee',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (context) => const SplashScreen(),
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.register: (context) => const RegisterScreen(),

          // Customer
          AppRoutes.customerHome: (context) => const HomeScreen(),
          AppRoutes.customerMenu: (context) => const MenuScreen(),
          AppRoutes.customerCart: (context) => const CartScreen(),
          AppRoutes.customerCheckout: (context) => const CheckoutScreen(),
          AppRoutes.customerOrderHistory: (context) => const OrderHistoryScreen(),
          AppRoutes.customerProfile: (context) => const ProfileScreen(),
          AppRoutes.customerEditProfile: (context) => const EditProfileScreen(),

          // Admin
          AppRoutes.adminProducts: (context) => const ProductManagementScreen(),
          AppRoutes.adminAddProduct: (context) => const AddProductScreen(),
          AppRoutes.adminCategories: (context) => const CategoryManagementScreen(),
          AppRoutes.adminAddCategory: (context) => const AddCategoryScreen(),
          AppRoutes.adminOrders: (context) => const OrderManagementScreen(),
          AppRoutes.adminUsers: (context) => const UserManagementScreen(),
          AppRoutes.adminProfile: (context) => const AdminProfileScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.customerDetailProduct) {
            final product = settings.arguments as ProductModel;
            return MaterialPageRoute(
              builder: (context) => DetailProductScreen(product: product),
            );
          }
          if (settings.name == AppRoutes.customerOrderDetail) {
            final order = settings.arguments as OrderModel;
            return MaterialPageRoute(
              builder: (context) => OrderDetailScreen(order: order),
            );
          }
          if (settings.name == AppRoutes.adminEditProduct) {
            final product = settings.arguments as ProductModel;
            return MaterialPageRoute(
              builder: (context) => EditProductScreen(product: product),
            );
          }
          if (settings.name == AppRoutes.adminEditCategory) {
            final category = settings.arguments as CategoryModel;
            return MaterialPageRoute(
              builder: (context) => EditCategoryScreen(category: category),
            );
          }
          if (settings.name == AppRoutes.adminOrderDetail) {
            final order = settings.arguments as OrderModel;
            return MaterialPageRoute(
              builder: (context) => AdminOrderDetailScreen(order: order),
            );
          }
          return null;
        },
      ),
    );
  }
}
