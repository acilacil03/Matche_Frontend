import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// Helper function for order status color
Color _getOrderStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return AppColors.warning;
    case 'processing':
      return AppColors.sageGreen;
    case 'ready':
    case 'shipped':
    case 'dikirim':
      return const Color(0xFF1976D2);
    case 'completed':
      return AppColors.success;
    case 'cancelled':
      return AppColors.error;
    default:
      return AppColors.darkGreen;
  }
}

// ==========================================
// 1. ORDER HISTORY SCREEN (SCREEN 9 IN REFERENCE)
// ==========================================
class OrderHistoryScreen extends StatefulWidget {
  final bool isEmbedded;
  const OrderHistoryScreen({super.key, this.isEmbedded = false});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final List<Map<String, String>> _statusFilters = [
    {'label': 'Semua', 'value': 'all'},
    {'label': 'Diproses', 'value': 'processing'},
    {'label': 'Dikirim', 'value': 'shipped'},
    {'label': 'Selesai', 'value': 'completed'},
  ];

  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchMyOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        automaticallyImplyLeading: !widget.isEmbedded,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status Filter Pills (Screen 9 Reference: "Semua", "Diproses", "Dikirim", "Selesai")
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                itemCount: _statusFilters.length,
                itemBuilder: (context, index) {
                  final filter = _statusFilters[index];
                  final isSelected = _currentFilter == filter['value'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentFilter = filter['value']!;
                        });
                        orderProvider.fetchMyOrders(status: filter['value']);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.darkGreen : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.darkGreen : AppColors.border,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            filter['label']!,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textDark,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Orders List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.darkGreen,
                onRefresh: () async => orderProvider.fetchMyOrders(status: _currentFilter),
                child: Builder(
                  builder: (context) {
                    if (orderProvider.isLoading && orderProvider.orders.isEmpty) {
                      return const LoadingWidget(message: 'Memuat riwayat pesanan...');
                    }

                    final displayOrders = _currentFilter == 'all'
                        ? orderProvider.orders
                        : orderProvider.orders.where((o) {
                            if (_currentFilter == 'shipped') {
                              return o.status.toLowerCase() == 'ready' || o.status.toLowerCase() == 'shipped';
                            }
                            return o.status.toLowerCase() == _currentFilter.toLowerCase();
                          }).toList();

                    if (displayOrders.isEmpty) {
                      return const EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'Belum Ada Pesanan',
                        subtitle: 'Anda belum memiliki transaksi pesanan pada status ini.',
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      itemCount: displayOrders.length,
                      itemBuilder: (context, index) {
                        final order = displayOrders[index];
                        final statusColor = _getOrderStatusColor(order.status);
                        final firstItemImage = order.items.isNotEmpty ? order.items.first.imageUrl : null;

                        return GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.customerOrderDetail,
                              arguments: order,
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border, width: 1),
                            ),
                            child: Row(
                              children: [
                                // Thumbnail of ordered item (Screen 9 Reference)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: SizedBox(
                                    width: 64,
                                    height: 64,
                                    child: firstItemImage != null && firstItemImage.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: firstItemImage,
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
                                const SizedBox(width: 14),

                                // Order Details (Number, Date, Status pill, Price)
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.orderNumber,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${Helpers.formatDate(order.createdAt).split(',').first} • ${order.itemCount} Item',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textLight,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      // Soft status pill badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          order.statusDisplay,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 10.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        Helpers.formatCurrency(order.totalPrice),
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Chevron Right Icon
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.textLight,
                                  size: 20,
                                ),
                              ],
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
}

// ==========================================
// 2. ORDER DETAIL SCREEN
// ==========================================
class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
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

  @override
  Widget build(BuildContext context) {
    final order = _fullOrder ?? widget.order;
    final statusColor = _getOrderStatusColor(order.status);

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text(order.orderNumber),
      ),
      body: _isLoading && order.items.isEmpty
          ? const LoadingWidget(message: 'Memuat rincian pesanan...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.receipt_rounded, color: statusColor, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.statusDisplay,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: statusColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Helpers.formatDate(order.createdAt),
                                style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Delivery / Pickup Address Card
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
                          'Informasi Pengiriman',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18, color: AppColors.darkGreen),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                order.deliveryAddress ?? 'Ambil di Gerai MATCHÉ',
                                style: const TextStyle(fontSize: 13, color: AppColors.textMedium, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                        if (order.notes != null && order.notes!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.edit_note_rounded, size: 18, color: AppColors.textLight),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Catatan: ${order.notes!}',
                                  style: const TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic, color: AppColors.textLight),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Items List Card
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
                          'Daftar Minuman',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 14),
                        ...order.items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                        ? CachedNetworkImage(imageUrl: item.imageUrl!, fit: BoxFit.cover)
                                        : Container(
                                            color: AppColors.cream,
                                            child: const Icon(Icons.local_cafe, color: AppColors.sageGreen, size: 22),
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
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.quantity} x ${Helpers.formatCurrency(item.unitPrice)}',
                                        style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  Helpers.formatCurrency(item.subtotal),
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppColors.textDark),
                                ),
                              ],
                            ),
                          );
                        }),
                        const Divider(color: AppColors.border, height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Metode Bayar',
                              style: TextStyle(fontSize: 13, color: AppColors.textMedium),
                            ),
                            Text(
                              order.paymentMethod.toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
                            ),
                            Text(
                              Helpers.formatCurrency(order.totalPrice),
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}
