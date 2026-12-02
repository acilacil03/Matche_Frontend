import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// Smooth Sales Chart Painter (Screen 11 Reference: "Penjualan 7 Hari Terakhir")
class SalesChartPainter extends CustomPainter {
  final List<double> dataPoints; // Values from 0.0 to 1.0

  SalesChartPainter({required this.dataPoints});

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final linePaint = Paint()
      ..color = const Color(0xFF2E6B9E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF2E6B9E).withValues(alpha: 0.25),
          const Color(0xFF2E6B9E).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (dataPoints.length - 1);

    path.moveTo(0, size.height * (1.0 - dataPoints[0]));
    fillPath.moveTo(0, size.height);
    fillPath.lineTo(0, size.height * (1.0 - dataPoints[0]));

    for (int i = 0; i < dataPoints.length - 1; i++) {
      final x1 = i * stepX;
      final y1 = size.height * (1.0 - dataPoints[i]);
      final x2 = (i + 1) * stepX;
      final y2 = size.height * (1.0 - dataPoints[i + 1]);

      final controlX = (x1 + x2) / 2;
      path.cubicTo(controlX, y1, controlX, y2, x2, y2);
      fillPath.cubicTo(controlX, y1, controlX, y2, x2, y2);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    // Draw little dots at each point
    final dotPaint = Paint()..color = const Color(0xFF2E6B9E);
    final dotWhite = Paint()..color = Colors.white;

    for (int i = 0; i < dataPoints.length; i++) {
      final x = i * stepX;
      final y = size.height * (1.0 - dataPoints[i]);
      canvas.drawCircle(Offset(x, y), 3.5, dotPaint);
      canvas.drawCircle(Offset(x, y), 1.8, dotWhite);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// 1. PRODUCT MANAGEMENT & DASHBOARD SCREEN
// ==========================================
class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _activeView = 0; // 0 = Dashboard (Screen 11), 1 = Kelola Produk (Screen 12)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().fetchCategories();
      context.read<ProductProvider>().fetchProducts();
      context.read<OrderProvider>().fetchAllOrders();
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

  Future<void> _handleDelete(ProductModel product) async {
    final confirm = await Helpers.showConfirmDialog(
      context,
      title: 'Hapus Produk?',
      message: 'Apakah Anda yakin ingin menghapus "${product.name}"? Tindakan ini tidak dapat dibatalkan.',
      confirmText: 'Hapus',
      isDestructive: true,
    );

    if (confirm && mounted) {
      final success = await context.read<ProductProvider>().deleteProduct(product.id);
      if (mounted) {
        if (success) {
          Helpers.showSuccessSnackbar(context, 'Produk "${product.name}" berhasil dihapus.');
        } else {
          Helpers.showErrorSnackbar(context, 'Gagal menghapus produk.');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text(_activeView == 0 ? 'Dashboard' : 'Kelola Produk'),
        actions: [
          // Switch between Dashboard & Kelola Produk
          IconButton(
            icon: Icon(_activeView == 0 ? Icons.inventory_2_outlined : Icons.dashboard_outlined),
            tooltip: _activeView == 0 ? 'Tampilan Kelola Produk' : 'Tampilan Dashboard',
            onPressed: () {
              setState(() {
                _activeView = _activeView == 0 ? 1 : 0;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan Data',
            onPressed: () {
              productProvider.fetchProducts();
              orderProvider.fetchAllOrders();
            },
          ),
        ],
      ),
      drawer: _buildAdminDrawer(context, user),
      floatingActionButton: _activeView == 1
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.darkGreen,
              foregroundColor: Colors.white,
              elevation: 2,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Produk', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddProduct),
            )
          : null,
      body: SafeArea(
        child: _activeView == 0
            ? _buildDashboardView(productProvider, orderProvider, user)
            : _buildProductListView(productProvider),
      ),
    );
  }

  // ==========================================
  // VIEW A: DASHBOARD STATS (SCREEN 11 REFERENCE)
  // ==========================================
  Widget _buildDashboardView(
    ProductProvider productProvider,
    OrderProvider orderProvider,
    UserModel? user,
  ) {
    final totalProducts = productProvider.products.length;
    final totalOrders = orderProvider.allOrders.length;
    final totalIncome = orderProvider.allOrders.fold<double>(
      0.0,
      (sum, o) => sum + (o.status.toLowerCase() == 'completed' ? o.totalPrice : o.totalPrice * 0.5),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 Stat Cards Grid (Screen 11 Reference: Total Produk, Total Pesanan, Total Pengguna, Pendapatan)
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Produk',
                  value: totalProducts.toString(),
                  icon: Icons.inventory_2_outlined,
                  iconColor: const Color(0xFF1976D2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Total Pesanan',
                  value: totalOrders.toString(),
                  icon: Icons.receipt_long_outlined,
                  iconColor: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Pengguna',
                  value: '1.2k',
                  icon: Icons.people_outline_rounded,
                  iconColor: const Color(0xFF388E3C),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Pendapatan',
                  value: totalIncome > 1000000
                      ? 'Rp ${(totalIncome / 1000000).toStringAsFixed(1)}jt'
                      : Helpers.formatCurrency(totalIncome),
                  icon: Icons.monetization_on_outlined,
                  iconColor: const Color(0xFFE65100),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Sales Chart Card: "Penjualan 7 Hari Terakhir" (Screen 11 Reference)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Penjualan 7 Hari Terakhir',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: SalesChartPainter(
                      dataPoints: const [0.2, 0.45, 0.35, 0.65, 0.55, 0.85, 0.7],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sen', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                    Text('Sel', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                    Text('Rab', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                    Text('Kam', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                    Text('Jum', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                    Text('Sab', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                    Text('Min', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Recent Orders List (Screen 11 Reference: "Pesanan Terbaru")
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pesanan Terbaru',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.adminOrders),
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (orderProvider.allOrders.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Text('Belum ada pesanan terbaru.', style: TextStyle(color: AppColors.textLight)),
              ),
            )
          else
            ...orderProvider.allOrders.take(3).map((order) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.adminOrderDetail,
                        arguments: order,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.cream,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.local_cafe_rounded, color: AppColors.darkGreen, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.orderNumber,
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                ),
                                Text(
                                  Helpers.formatCurrency(order.totalPrice),
                                  style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.darkGreen.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              order.statusDisplay,
                              style: const TextStyle(
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.textLight, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: AppColors.textMedium, fontWeight: FontWeight.w500),
              ),
              Icon(icon, color: iconColor, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // VIEW B: KELOLA PRODUK TABLE (SCREEN 12 REFERENCE)
  // ==========================================
  Widget _buildProductListView(ProductProvider productProvider) {
    return Column(
      children: [
        // Top Search Bar (Screen 12 Reference)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearch,
                    style: const TextStyle(fontSize: 13, color: AppColors.textDark),
                    decoration: InputDecoration(
                      hintText: 'Cari produk...',
                      hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textLight),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textLight, size: 18),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Tambah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.adminAddProduct),
              ),
            ],
          ),
        ),

        // Products Count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Produk: ${productProvider.products.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.textDark,
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.category_outlined, size: 15, color: AppColors.sageGreen),
                label: const Text('Kelola Kategori', style: TextStyle(color: AppColors.sageGreen, fontSize: 12, fontWeight: FontWeight.w600)),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.adminCategories),
              ),
            ],
          ),
        ),

        // Product List (Table-like rows matching Screen 12 Reference)
        Expanded(
          child: RefreshIndicator(
            color: AppColors.darkGreen,
            onRefresh: () async {
              await productProvider.fetchProducts(search: _searchController.text);
            },
            child: Builder(
              builder: (context) {
                if (productProvider.isLoading && productProvider.products.isEmpty) {
                  return const LoadingWidget(message: 'Memuat data produk...');
                }

                if (productProvider.products.isEmpty) {
                  return EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Belum Ada Produk',
                    subtitle: 'Klik tombol Tambah Produk untuk menambahkan menu baru.',
                    actionText: 'Tambah Produk',
                    onAction: () => Navigator.pushNamed(context, AppRoutes.adminAddProduct),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: productProvider.products.length,
                  itemBuilder: (context, index) {
                    final product = productProvider.products[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _showProductDetailModal(context, product),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                // Number Index
                                SizedBox(
                                  width: 22,
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.textLight),
                                  ),
                                ),
                                // Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 56,
                                    height: 56,
                                    child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: product.imageUrl!,
                                            fit: BoxFit.cover,
                                            placeholder: (c, u) => Container(color: AppColors.cream),
                                            errorWidget: (c, u, e) => Container(
                                              color: AppColors.cream,
                                              child: const Icon(Icons.local_cafe_rounded, color: AppColors.sageGreen),
                                            ),
                                          )
                                        : Container(
                                            color: AppColors.cream,
                                            child: const Icon(Icons.local_cafe_rounded, color: AppColors.sageGreen),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Name & Price
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        Helpers.formatCurrency(product.price),
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textMedium,
                                        ),
                                      ),
                                      if (product.categoryName != null)
                                        Text(
                                          product.categoryName!,
                                          style: const TextStyle(fontSize: 10.5, color: AppColors.sageGreen),
                                        ),
                                    ],
                                  ),
                                ),
                                // Action Icons: Edit & Delete
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, color: AppColors.sageGreen, size: 19),
                                      tooltip: 'Edit Produk',
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          AppRoutes.adminEditProduct,
                                          arguments: product,
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 19),
                                      tooltip: 'Hapus Produk',
                                      onPressed: () => _handleDelete(product),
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
    );
  }

  void _showProductDetailModal(BuildContext context, ProductModel product) {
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
                  'Detail Produk',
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
            const SizedBox(height: 14),

            // Product Image
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 190,
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (c, u) => Container(color: AppColors.cream),
                          errorWidget: (c, u, e) => Container(
                            color: AppColors.cream,
                            child: const Icon(Icons.local_cafe_rounded, size: 54, color: AppColors.sageGreen),
                          ),
                        )
                      : Container(
                          color: AppColors.cream,
                          child: const Icon(Icons.local_cafe_rounded, size: 54, color: AppColors.sageGreen),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Name & Price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  Helpers.formatCurrency(product.price),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Badges (Category & Best Seller)
            Wrap(
              spacing: 8,
              children: [
                if (product.categoryName != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.sageGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      product.categoryName!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                if (product.isBestSeller)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
                        SizedBox(width: 4),
                        Text(
                          'Best Seller',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            const Text(
              'Deskripsi Produk',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              product.description != null && product.description!.isNotEmpty
                  ? product.description!
                  : 'Belum ada deskripsi untuk produk ini.',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMedium,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Produk'),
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
                        AppRoutes.adminEditProduct,
                        arguments: product,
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
            // Admin Panel Brand Header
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
              isSelected: _activeView == 0,
              onTap: () {
                Navigator.pop(context);
                setState(() => _activeView = 0);
              },
            ),
            _buildDrawerTile(
              icon: Icons.inventory_2_outlined,
              title: 'Produk',
              isSelected: _activeView == 1,
              onTap: () {
                Navigator.pop(context);
                setState(() => _activeView = 1);
              },
            ),
            _buildDrawerTile(
              icon: Icons.category_outlined,
              title: 'Kategori',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.adminCategories);
              },
            ),
            _buildDrawerTile(
              icon: Icons.receipt_long_outlined,
              title: 'Pesanan',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.adminOrders);
              },
            ),
            _buildDrawerTile(
              icon: Icons.people_outline_rounded,
              title: 'Pengguna',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.adminUsers);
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
                  title: 'Logout Admin?',
                  message: 'Apakah Anda yakin ingin keluar dari sesi admin?',
                  confirmText: 'Keluar',
                  isDestructive: true,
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
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ?? (isSelected ? Colors.white : Colors.white70),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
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
// 2. ADD PRODUCT SCREEN
// ==========================================
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  int? _selectedCategoryId;
  bool _isBestSeller = false;
  XFile? _selectedImage;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categories = context.read<CategoryProvider>().categories;
      if (categories.isNotEmpty) {
        setState(() {
          _selectedCategoryId = categories.first.id;
        });
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _selectedImage = picked;
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackbar(context, 'Gagal memilih gambar: $e');
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      Helpers.showErrorSnackbar(context, 'Pilih kategori produk.');
      return;
    }

    final productProvider = context.read<ProductProvider>();
    final price = double.tryParse(_priceController.text.replaceAll('.', '').replaceAll(',', '')) ?? 0.0;

    final success = await productProvider.createProduct(
      name: _nameController.text,
      categoryId: _selectedCategoryId!,
      price: price,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      isBestSeller: _isBestSeller,
      image: _selectedImage,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackbar(context, 'Produk "${_nameController.text}" berhasil ditambahkan!');
      Navigator.pop(context);
    } else {
      Helpers.showErrorSnackbar(
        context,
        productProvider.errorMessage ?? 'Gagal menambahkan produk.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final productProvider = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Tambah Produk Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Picker Area
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border, width: 1.2),
                      image: _imageBytes != null
                          ? DecorationImage(
                              image: MemoryImage(_imageBytes!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _imageBytes == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined, size: 42, color: AppColors.sageGreen),
                              SizedBox(height: 8),
                              Text(
                                'Upload Foto Produk',
                                style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'JPG, PNG • Maks 5 MB (Cloudinary)',
                                style: TextStyle(color: AppColors.textMedium, fontSize: 11),
                              ),
                            ],
                          )
                        : Container(
                            alignment: Alignment.topRight,
                            padding: const EdgeInsets.all(10),
                            child: CircleAvatar(
                              backgroundColor: Colors.black.withValues(alpha: 0.6),
                              radius: 16,
                              child: const Icon(Icons.edit, color: Colors.white, size: 16),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Name
              CustomTextField(
                controller: _nameController,
                label: 'Nama Produk',
                hintText: 'Contoh: Iced Matcha Latte',
                prefixIcon: Icons.local_cafe_outlined,
                validator: (val) => Validators.required(val, 'Nama produk wajib diisi'),
              ),
              const SizedBox(height: 16),

              // Category Dropdown
              const Text(
                'Kategori Produk',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: _selectedCategoryId,
                    hint: const Text('Pilih Kategori'),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.sageGreen),
                    items: categoryProvider.categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat.id,
                        child: Text(cat.name, style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedCategoryId = val;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Price
              CustomTextField(
                controller: _priceController,
                label: 'Harga (Rupiah)',
                hintText: 'Contoh: 35000',
                prefixIcon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                validator: (val) => Validators.positiveNumber(val, 'Harga'),
              ),
              const SizedBox(height: 16),

              // Description
              CustomTextField(
                controller: _descriptionController,
                label: 'Deskripsi Produk',
                hintText: 'Tuliskan rasa, bahan utama, dan catatan minuman...',
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Best Seller Switch
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.star_outline_rounded, color: AppColors.darkGreen),
                        SizedBox(width: 8),
                        Text(
                          'Tandai Sebagai Popular Menu',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textDark),
                        ),
                      ],
                    ),
                    Switch(
                      value: _isBestSeller,
                      activeTrackColor: AppColors.darkGreen,
                      onChanged: (val) {
                        setState(() {
                          _isBestSeller = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Submit Button
              CustomButton(
                text: 'Simpan Produk',
                isLoading: productProvider.isLoading,
                onPressed: _handleSubmit,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. EDIT PRODUCT SCREEN
// ==========================================
class EditProductScreen extends StatefulWidget {
  final ProductModel product;
  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  final ImagePicker _picker = ImagePicker();

  late int _selectedCategoryId;
  late bool _isBestSeller;
  XFile? _selectedImage;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(text: widget.product.price.toInt().toString());
    _descriptionController = TextEditingController(text: widget.product.description ?? '');
    _selectedCategoryId = widget.product.categoryId;
    _isBestSeller = widget.product.isBestSeller;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _selectedImage = picked;
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        Helpers.showErrorSnackbar(context, 'Gagal memilih gambar: $e');
      }
    }
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    final productProvider = context.read<ProductProvider>();
    final price = double.tryParse(_priceController.text.replaceAll('.', '').replaceAll(',', '')) ?? widget.product.price;

    final success = await productProvider.updateProduct(
      widget.product.id,
      name: _nameController.text,
      categoryId: _selectedCategoryId,
      price: price,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      isBestSeller: _isBestSeller,
      image: _selectedImage,
    );

    if (!mounted) return;

    if (success) {
      Helpers.showSuccessSnackbar(context, 'Produk "${_nameController.text}" berhasil diperbarui!');
      Navigator.pop(context);
    } else {
      Helpers.showErrorSnackbar(
        context,
        productProvider.errorMessage ?? 'Gagal memperbarui produk.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final productProvider = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Edit Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Preview / Picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border, width: 1.2),
                      image: _imageBytes != null
                          ? DecorationImage(
                              image: MemoryImage(_imageBytes!),
                              fit: BoxFit.cover,
                            )
                          : (widget.product.imageUrl != null && widget.product.imageUrl!.isNotEmpty
                              ? DecorationImage(
                                  image: CachedNetworkImageProvider(widget.product.imageUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null),
                    ),
                    child: Container(
                      alignment: Alignment.bottomRight,
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.camera_alt_outlined, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Ganti Foto',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Name
              CustomTextField(
                controller: _nameController,
                label: 'Nama Produk',
                hintText: 'Nama produk',
                prefixIcon: Icons.local_cafe_outlined,
                validator: (val) => Validators.required(val, 'Nama produk wajib diisi'),
              ),
              const SizedBox(height: 16),

              // Category Dropdown
              const Text(
                'Kategori Produk',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: _selectedCategoryId,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.sageGreen),
                    items: categoryProvider.categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat.id,
                        child: Text(cat.name, style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedCategoryId = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Price
              CustomTextField(
                controller: _priceController,
                label: 'Harga (Rupiah)',
                hintText: 'Harga produk',
                prefixIcon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                validator: (val) => Validators.positiveNumber(val, 'Harga'),
              ),
              const SizedBox(height: 16),

              // Description
              CustomTextField(
                controller: _descriptionController,
                label: 'Deskripsi Produk',
                hintText: 'Deskripsi singkat...',
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Best Seller Switch
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.star_outline_rounded, color: AppColors.darkGreen),
                        SizedBox(width: 8),
                        Text(
                          'Tandai Sebagai Popular Menu',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textDark),
                        ),
                      ],
                    ),
                    Switch(
                      value: _isBestSeller,
                      activeTrackColor: AppColors.darkGreen,
                      onChanged: (val) {
                        setState(() {
                          _isBestSeller = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Save Button
              CustomButton(
                text: 'Simpan Perubahan',
                isLoading: productProvider.isLoading,
                onPressed: _handleUpdate,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
