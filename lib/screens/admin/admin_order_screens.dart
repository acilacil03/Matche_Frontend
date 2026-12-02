import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// ==========================================
// 1. ORDER MANAGEMENT SCREEN (ADMIN) — MATCHES SCREEN 13
// ==========================================
class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _currentFilter = 'all';

  final List<Map<String, String>> _statusOptions = [
    {'label': 'Semua Status', 'value': 'all'},
    {'label': 'Menunggu', 'value': 'pending'},
    {'label': 'Diproses', 'value': 'processing'},
    {'label': 'Dikirim', 'value': 'shipped'},
    {'label': 'Selesai', 'value': 'completed'},
    {'label': 'Dibatalkan', 'value': 'cancelled'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchAllOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFFF3CD);
      case 'processing':
        return const Color(0xFFFFEDD5); // Soft orange
      case 'shipped':
        return const Color(0xFFD1E7DD); // Soft green
      case 'completed':
        return const Color(0xFFDCFCE7); // Bright soft green
      case 'cancelled':
        return const Color(0xFFF8D7DA);
      default:
        return const Color(0xFFE2E8F0);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFF856404);
      case 'processing':
        return const Color(0xFFC2410C); // Warm orange text
      case 'shipped':
        return const Color(0xFF0F5132);
      case 'completed':
        return const Color(0xFF15803D);
      case 'cancelled':
        return const Color(0xFF842029);
      default:
        return AppColors.textDark;
    }
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'processing':
        return 'Diproses';
      case 'shipped':
        return 'Dikirim';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Future<void> _showUpdateStatusSheet(OrderModel order) async {
    final List<String> statuses = ['pending', 'processing', 'completed', 'cancelled'];

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ubah Status Pesanan',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textDark),
                    ),
                    Text(
                      order.orderNumber,
                      style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 16),
            ...statuses.map((s) {
              final isCurrent = order.status.toLowerCase() == s;
              final textColor = _getStatusTextColor(s);
              final bgColor = _getStatusBgColor(s);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: isCurrent ? textColor : AppColors.border),
                  ),
                  tileColor: isCurrent ? bgColor : Colors.white,
                  leading: Icon(
                    isCurrent ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                    color: isCurrent ? textColor : AppColors.textLight,
                    size: 20,
                  ),
                  title: Text(
                    _getStatusLabel(s),
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: isCurrent ? textColor : AppColors.textDark,
                      fontSize: 13,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final success = await context.read<OrderProvider>().updateOrderStatus(order.id, s);
                    if (mounted) {
                      if (success) {
                        Helpers.showSuccessSnackbar(context, 'Status pesanan diubah ke ${_getStatusLabel(s)}.');
                      } else {
                        Helpers.showErrorSnackbar(context, 'Gagal mengubah status pesanan.');
                      }
                    }
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final user = context.watch<AuthProvider>().user;

    // Filter and search
    final query = _searchController.text.trim().toLowerCase();
    final filteredOrders = orderProvider.allOrders.where((order) {
      final matchesFilter = _currentFilter == 'all' || order.status.toLowerCase() == _currentFilter.toLowerCase();
      final matchesQuery = query.isEmpty ||
          order.orderNumber.toLowerCase().contains(query) ||
          (order.customerName ?? '').toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      drawer: _buildAdminDrawer(context, user),
      appBar: AppBar(
        title: const Text('Kelola Pesanan'),
        actions: [
          // Admin Profile Pill (Screen 13 Reference)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminProfile),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.cream,
                      backgroundImage: user?.photoUrl != null && user!.photoUrl!.isNotEmpty
                          ? CachedNetworkImageProvider(user.photoUrl!)
                          : null,
                      child: user?.photoUrl == null || user!.photoUrl!.isEmpty
                          ? const Icon(Icons.person, size: 14, color: AppColors.darkGreen)
                          : null,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      user?.name.split(' ').first ?? 'Admin',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.textLight),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Controls: Status Dropdown & Search Bar (Screen 13 Reference)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  // Status Filter Dropdown Pill
                  Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(21),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _currentFilter,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textMedium),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                        items: _statusOptions.map((opt) {
                          return DropdownMenuItem<String>(
                            value: opt['value'],
                            child: Text(opt['label']!),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _currentFilter = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Search Bar Input Pill
                  Expanded(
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
                          hintText: 'Cari pesanan...',
                          hintStyle: TextStyle(fontSize: 12, color: AppColors.textLight),
                          prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.textMedium),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Order Table Header (Screen 13 Reference: No, No Pesanan, Tanggal, Total, Status, Aksi)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      'No',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMedium),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'No Pesanan',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMedium),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Total',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMedium),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Text(
                        'Status',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMedium),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Center(
                      child: Text(
                        'Aksi',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMedium),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Orders Table Body List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.darkGreen,
                onRefresh: () async => orderProvider.fetchAllOrders(),
                child: Builder(
                  builder: (context) {
                    if (orderProvider.isLoading && orderProvider.allOrders.isEmpty) {
                      return const LoadingWidget(message: 'Memuat pesanan...');
                    }

                    if (filteredOrders.isEmpty) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Tidak Ada Pesanan',
                          subtitle: 'Belum ada data pesanan yang cocok.',
                        ),
                      );
                    }

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
                        border: Border(
                          left: BorderSide(color: AppColors.border),
                          right: BorderSide(color: AppColors.border),
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: filteredOrders.length,
                        separatorBuilder: (c, i) => const Divider(height: 1, color: AppColors.border),
                        itemBuilder: (context, index) {
                          final order = filteredOrders[index];
                          final statusBg = _getStatusBgColor(order.status);
                          final statusColor = _getStatusTextColor(order.status);
                          final statusLabel = _getStatusLabel(order.status);

                          return InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.adminOrderDetail,
                                arguments: order,
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  // No
                                  SizedBox(
                                    width: 24,
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMedium,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // No Pesanan & Tanggal
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          order.orderNumber,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          Helpers.formatDate(order.createdAt),
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: AppColors.textLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Total Price
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      Helpers.formatCurrency(order.totalPrice),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ),

                                  // Status Badge Pill (Screen 13 Reference)
                                  Expanded(
                                    flex: 2,
                                    child: Center(
                                      child: GestureDetector(
                                        onTap: () => _showUpdateStatusSheet(order),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: statusBg,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            statusLabel,
                                            style: TextStyle(
                                              color: statusColor,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Aksi Eye Button (Screen 13 Reference)
                                  SizedBox(
                                    width: 40,
                                    child: Center(
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.adminOrderDetail,
                                            arguments: order,
                                          );
                                        },
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: AppColors.sageGreen.withValues(alpha: 0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.visibility_outlined,
                                            size: 16,
                                            color: AppColors.darkGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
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
            // Admin Brand Header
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
              isSelected: true, // Active on this screen!
              onTap: () => Navigator.pop(context),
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
// 2. ADMIN ORDER DETAIL SCREEN
// ==========================================
class AdminOrderDetailScreen extends StatefulWidget {
  final OrderModel order;
  const AdminOrderDetailScreen({super.key, required this.order});

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  OrderModel? _fullOrder;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fullOrder = widget.order;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetail();
    });
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    final detail = await context.read<OrderProvider>().fetchOrderDetail(widget.order.id);
    if (mounted && detail != null) {
      setState(() {
        _fullOrder = detail;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFFF3CD);
      case 'processing':
        return const Color(0xFFFFEDD5);
      case 'shipped':
        return const Color(0xFFD1E7DD);
      case 'completed':
        return const Color(0xFFDCFCE7);
      case 'cancelled':
        return const Color(0xFFF8D7DA);
      default:
        return const Color(0xFFE2E8F0);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFF856404);
      case 'processing':
        return const Color(0xFFC2410C);
      case 'shipped':
        return const Color(0xFF0F5132);
      case 'completed':
        return const Color(0xFF15803D);
      case 'cancelled':
        return const Color(0xFF842029);
      default:
        return AppColors.textDark;
    }
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'processing':
        return 'Diproses';
      case 'shipped':
        return 'Dikirim';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Future<void> _updateStatus(String status) async {
    final success = await context.read<OrderProvider>().updateOrderStatus(widget.order.id, status);
    if (mounted) {
      if (success) {
        Helpers.showSuccessSnackbar(context, 'Status pesanan diubah ke ${_getStatusLabel(status)}.');
        _loadDetail();
      } else {
        Helpers.showErrorSnackbar(context, 'Gagal mengubah status pesanan.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _fullOrder ?? widget.order;
    final statusBg = _getStatusBgColor(order.status);
    final statusColor = _getStatusTextColor(order.status);
    final statusLabel = _getStatusLabel(order.status);

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text('Detail Pesanan (${order.orderNumber})'),
      ),
      body: _isLoading && order.items.isEmpty
          ? const LoadingWidget(message: 'Memuat detail pesanan...')
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Banner Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.orderNumber,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textDark),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Helpers.formatDate(order.createdAt),
                              style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Customer Details Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pelanggan',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.cream,
                              child: const Icon(Icons.person, color: AppColors.darkGreen, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.customerName ?? 'Pelanggan',
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppColors.textDark),
                                  ),
                                  Text(
                                    order.customerEmail ?? '-',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Ordered Items Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daftar Menu Dipesan',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 14),
                        ...order.items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 48,
                                      height: 48,
                                      child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: item.imageUrl!,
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
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.productName,
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textDark),
                                        ),
                                        Text(
                                          '${item.quantity}x • ${Helpers.formatCurrency(item.unitPrice)}',
                                          style: const TextStyle(fontSize: 11.5, color: AppColors.textMedium),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Helpers.formatCurrency(item.subtotal),
                                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark, fontSize: 13.5),
                                  ),
                                ],
                              ),
                            )),
                        const Divider(color: AppColors.border, height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pesanan',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.textDark),
                            ),
                            Text(
                              Helpers.formatCurrency(order.totalPrice),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.darkGreen),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Quick Status Action Buttons
                  const Text(
                    'Perbarui Status Pesanan',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildStatusActionBtn('pending', 'Menunggu', const Color(0xFFFFF3CD), const Color(0xFF856404), order.status),
                      _buildStatusActionBtn('processing', 'Diproses', const Color(0xFFFFEDD5), const Color(0xFFC2410C), order.status),
                      _buildStatusActionBtn('shipped', 'Dikirim', const Color(0xFFD1E7DD), const Color(0xFF0F5132), order.status),
                      _buildStatusActionBtn('completed', 'Selesai', const Color(0xFFDCFCE7), const Color(0xFF15803D), order.status),
                      _buildStatusActionBtn('cancelled', 'Batalkan', const Color(0xFFF8D7DA), const Color(0xFF842029), order.status),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusActionBtn(String statusKey, String label, Color bg, Color textCol, String currentStatus) {
    final isSelected = currentStatus.toLowerCase() == statusKey;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? textCol : Colors.white,
        foregroundColor: isSelected ? Colors.white : textCol,
        side: BorderSide(color: isSelected ? textCol : AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: isSelected ? null : () => _updateStatus(statusKey),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: isSelected ? Colors.white : textCol,
        ),
      ),
    );
  }
}
