import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

class MenuScreen extends StatefulWidget {
  final bool isEmbedded;
  const MenuScreen({super.key, this.isEmbedded = false});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryProvider = context.read<CategoryProvider>();
      context.read<ProductProvider>().fetchProducts(
            categoryId: categoryProvider.selectedCategoryId,
          );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final catId = context.read<CategoryProvider>().selectedCategoryId;
    context.read<ProductProvider>().fetchProducts(
          search: query,
          categoryId: catId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final productProvider = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Top Search Bar with Filter Icon (Screen 5 Reference)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  if (!widget.isEmbedded)
                    Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textDark),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearch,
                        style: const TextStyle(fontSize: 13.5, color: AppColors.textDark),
                        decoration: InputDecoration(
                          hintText: 'Search menu...',
                          hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 13),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textLight, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 18, color: AppColors.textLight),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearch('');
                                  },
                                )
                              : const Icon(Icons.tune_rounded, color: AppColors.textLight, size: 18),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Category Pills: "All", "Matcha", "Coffee", "Non Coffee" (Screen 5 Reference)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                children: [
                  CategoryCard(
                    label: 'All',
                    isSelected: categoryProvider.selectedCategoryId == null,
                    onTap: () {
                      categoryProvider.selectCategory(null);
                      productProvider.fetchProducts(search: _searchController.text);
                    },
                  ),
                  const SizedBox(width: 8),
                  ...categoryProvider.categories.map((cat) {
                    final isSelected = categoryProvider.selectedCategoryId == cat.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: CategoryCard(
                        label: cat.name,
                        isSelected: isSelected,
                        onTap: () {
                          if (isSelected) {
                            categoryProvider.selectCategory(null);
                            productProvider.fetchProducts(search: _searchController.text);
                          } else {
                            categoryProvider.selectCategory(cat.id);
                            productProvider.fetchProducts(
                              categoryId: cat.id,
                              search: _searchController.text,
                            );
                          }
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 2-Column Product Grid (Screen 5 Reference)
            Expanded(
              child: RefreshIndicator(
                color: AppColors.darkGreen,
                onRefresh: () async {
                  await productProvider.fetchProducts(
                    categoryId: categoryProvider.selectedCategoryId,
                    search: _searchController.text,
                  );
                },
                child: Builder(
                  builder: (context) {
                    if (productProvider.isLoading && productProvider.products.isEmpty) {
                      return const LoadingWidget(message: 'Memuat katalog menu...');
                    }

                    if (productProvider.products.isEmpty) {
                      return const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Menu Tidak Ditemukan',
                        subtitle: 'Coba gunakan kata kunci lain atau pilih kategori yang berbeda.',
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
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
                              '${product.name} ditambahkan ke keranjang.',
                            );
                          },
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
}
