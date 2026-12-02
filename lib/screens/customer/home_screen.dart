import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';
import 'cart_screens.dart';
import 'menu_screen.dart';
import 'order_screens.dart';
import 'profile_screens.dart';

class HomeScreen extends StatefulWidget {
  final int initialTab;
  const HomeScreen({super.key, this.initialTab = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<CategoryProvider>().fetchCategories();
    context.read<ProductProvider>().fetchProducts();
    context.read<ProductProvider>().fetchBestSellers();
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildHomeView(),
      const MenuScreen(isEmbedded: true),
      const CartScreen(isEmbedded: true),
      const OrderHistoryScreen(isEmbedded: true),
      const ProfileScreen(isEmbedded: true),
    ];

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: screens[_currentIndex],
      bottomNavigationBar: CustomerBottomNavbar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }

  Widget _buildHomeView() {
    final categoryProvider = context.watch<CategoryProvider>();
    final productProvider = context.watch<ProductProvider>();

    // 4 Main Display Categories from reference: Matcha, Coffee, Non Coffee, Snack
    final predefinedCategories = [
      {'name': 'Matcha', 'icon': Icons.emoji_food_beverage_rounded, 'filter': 'matcha'},
      {'name': 'Coffee', 'icon': Icons.coffee_rounded, 'filter': 'coffee'},
      {'name': 'Non Coffee', 'icon': Icons.local_drink_rounded, 'filter': 'tea'},
      {'name': 'Snack', 'icon': Icons.bakery_dining_rounded, 'filter': 'pastry'},
    ];

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.darkGreen,
        onRefresh: () async => _loadData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: MATCHÉ Serif Logo & Notification Bell (Screen 4 Reference)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'MATCHÉ',
                    style: AppTheme.brandFont(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkGreen,
                      letterSpacing: 2.5,
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.textDark,
                        size: 20,
                      ),
                      onPressed: () {
                        Helpers.showInfoSnackbar(context, 'Tidak ada notifikasi baru saat ini.');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Hero Promotional Banner: "Refresh Your Day with MATCHÉ" (Screen 4 Reference)
              Container(
                width: double.infinity,
                height: 165,
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGreen.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // Subtle leaf background decor
                      Positioned(
                        top: 10,
                        left: 12,
                        child: Icon(
                          Icons.eco_rounded,
                          color: AppColors.lightSage.withValues(alpha: 0.25),
                          size: 32,
                        ),
                      ),
                      // Text & Order Now Button on Left
                      Positioned(
                        left: 22,
                        top: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Refresh\nYour Day',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'with MATCHÉ',
                              style: TextStyle(
                                color: AppColors.cream.withValues(alpha: 0.9),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 14),
                            // White Pill Button: "Order Now ->"
                            GestureDetector(
                              onTap: () => setState(() => _currentIndex = 1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Order Now',
                                      style: TextStyle(
                                        color: AppColors.darkGreen,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: AppColors.darkGreen,
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Matcha Drink Image on Right
                      Positioned(
                        right: -10,
                        top: -10,
                        bottom: -10,
                        width: 170,
                        child: CachedNetworkImage(
                          imageUrl:
                              'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?auto=format&fit=crop&w=500&q=80',
                          fit: BoxFit.cover,
                          placeholder: (c, u) => Container(color: Colors.transparent),
                          errorWidget: (c, u, e) => const Icon(Icons.local_cafe, color: Colors.white, size: 40),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Categories Row: Matcha, Coffee, Non Coffee, Snack (Screen 4 Reference)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: predefinedCategories.map((cat) {
                  return CategoryCard(
                    label: cat['name'] as String,
                    icon: cat['icon'] as IconData,
                    isSelected: false,
                    isGrid: true,
                    onTap: () {
                      // Find category or switch to menu
                      final match = categoryProvider.categories.firstWhere(
                        (c) => c.name.toLowerCase().contains((cat['filter'] as String).toLowerCase()),
                        orElse: () => categoryProvider.categories.isNotEmpty
                            ? categoryProvider.categories.first
                            : CategoryModel(id: 0, name: cat['name'] as String),
                      );
                      if (match.id > 0) {
                        categoryProvider.selectCategory(match.id);
                        productProvider.fetchProducts(categoryId: match.id);
                      }
                      setState(() => _currentIndex = 1);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // "Popular Menu" Header with "See All ->" (Screen 4 Reference)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Menu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _currentIndex = 1),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'See All',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: AppColors.darkGreen,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Popular Menu Cards (Horizontal Slider or Grid)
              Builder(
                builder: (context) {
                  if (productProvider.isLoading && productProvider.products.isEmpty) {
                    return const LoadingWidget(message: 'Memuat menu terfavorit...');
                  }

                  final popularList = productProvider.bestSellers.isNotEmpty
                      ? productProvider.bestSellers
                      : productProvider.products.take(4).toList();

                  if (popularList.isEmpty) {
                    return const EmptyState(
                      icon: Icons.local_cafe_outlined,
                      title: 'Belum Ada Menu Populer',
                      subtitle: 'Silakan periksa koneksi backend atau tambahkan produk baru.',
                    );
                  }

                  return SizedBox(
                    height: 248,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: popularList.length,
                      separatorBuilder: (c, i) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final product = popularList[index];
                        return SizedBox(
                          width: 156,
                          child: ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.customerDetailProduct,
                                arguments: product,
                              );
                            },
                            onAddToCart: () {
                              context.read<CartProvider>().addItem(product, quantity: 1);
                              Helpers.showSuccessSnackbar(
                                context,
                                '${product.name} dimasukkan ke keranjang.',
                              );
                            },
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 26),

              // Semua Menu / New Offerings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Koleksi Lengkap',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  Text(
                    '${productProvider.products.length} Minuman',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 2-Column Product Grid
              if (productProvider.products.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.70,
                  ),
                  itemCount: productProvider.products.length,
                  itemBuilder: (context, index) {
                    final product = productProvider.products[index];
                    return ProductCard(
                      product: product,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.customerDetailProduct,
                          arguments: product,
                        );
                      },
                      onAddToCart: () {
                        context.read<CartProvider>().addItem(product, quantity: 1);
                        Helpers.showSuccessSnackbar(
                          context,
                          '${product.name} dimasukkan ke keranjang.',
                        );
                      },
                    );
                  },
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
