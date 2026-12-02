import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

// ==========================================
// 1. CART SCREEN (SCREEN 7 IN REFERENCE)
// ==========================================
class CartScreen extends StatelessWidget {
  final bool isEmbedded;
  const CartScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    const deliveryFee = 10000.0;
    final totalWithDelivery = cart.isEmpty ? 0.0 : cart.totalPrice + deliveryFee;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text('Keranjang (${cart.totalItemCount})'),
        automaticallyImplyLeading: !isEmbedded,
        actions: [
          if (!cart.isEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textDark, size: 22),
              tooltip: 'Kosongkan Keranjang',
              onPressed: () async {
                final confirm = await Helpers.showConfirmDialog(
                  context,
                  title: 'Kosongkan Keranjang?',
                  message: 'Semua minuman di keranjang belanja Anda akan dihapus.',
                  confirmText: 'Kosongkan',
                  isDestructive: true,
                );
                if (confirm) {
                  cart.clearCart();
                  if (context.mounted) {
                    Helpers.showSuccessSnackbar(context, 'Keranjang berhasil dikosongkan.');
                  }
                }
              },
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Keranjang Masih Kosong',
              subtitle: 'Kamu belum menambahkan minuman MATCHÉ favorit ke keranjang.',
              actionText: 'Lihat Menu',
              onAction: () {
                if (!isEmbedded) {
                  Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
                }
              },
            )
          : Column(
              children: [
                // Cart Items List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Row(
                          children: [
                            // Product Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                width: 72,
                                height: 72,
                                child: item.product.imageUrl != null && item.product.imageUrl!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: item.product.imageUrl!,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Container(color: AppColors.cream),
                                        errorWidget: (context, url, error) => Container(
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

                            // Product Info & Stepper
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    Helpers.formatCurrency(item.product.price),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Stepper [-] 1 [+]
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.inputFill,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildQtyBtn(
                                          icon: Icons.remove,
                                          onTap: () {
                                            if (item.quantity > 1) {
                                              cart.updateQuantity(item.product.id, item.quantity - 1);
                                            } else {
                                              cart.removeFromCart(item.product.id);
                                            }
                                          },
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: Text(
                                            '${item.quantity}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        _buildQtyBtn(
                                          icon: Icons.add,
                                          onTap: () {
                                            cart.updateQuantity(item.product.id, item.quantity + 1);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Delete Trash Icon
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textLight, size: 20),
                              onPressed: () => cart.removeFromCart(item.product.id),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Order Summary Section (Screen 7 Reference)
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 16,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Subtotal',
                              style: TextStyle(fontSize: 13.5, color: AppColors.textMedium),
                            ),
                            Text(
                              Helpers.formatCurrency(cart.totalPrice),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Delivery',
                              style: TextStyle(fontSize: 13.5, color: AppColors.textMedium),
                            ),
                            Text(
                              Helpers.formatCurrency(deliveryFee),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(color: AppColors.border, thickness: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              Helpers.formatCurrency(totalWithDelivery),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // Dark Green Pill Button: "Checkout ->"
                        CustomButton(
                          text: 'Checkout',
                          hasArrow: true,
                          onPressed: () {
                            Navigator.pushNamed(context, AppRoutes.customerCheckout);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildQtyBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 14, color: AppColors.textDark),
      ),
    );
  }
}

// ==========================================
// 2. CHECKOUT SCREEN (SCREEN 8 IN REFERENCE)
// ==========================================
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _paymentMethod = 'Transfer Bank';
  final TextEditingController _addressController = TextEditingController(text: 'Jl. Melati No.123, Depok');
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final double _shippingFee = 10000.0;

  final List<Map<String, dynamic>> _paymentOptions = [
    {
      'name': 'Transfer Bank',
      'icon': Icons.account_balance_outlined,
      'code': 'bank_transfer',
    },
    {
      'name': 'E-Wallet (OVO, DANA, GoPay)',
      'icon': Icons.account_balance_wallet_outlined,
      'code': 'e_wallet',
    },
    {
      'name': 'COD (Bayar di Tempat)',
      'icon': Icons.payments_outlined,
      'code': 'cash',
    },
    {
      'name': 'QRIS',
      'icon': Icons.qr_code_scanner_rounded,
      'code': 'qris',
    },
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController.text = user?.name ?? 'Customer MATCHÉ';
  }

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _editAddressDialog() async {
    final tempController = TextEditingController(text: _addressController.text);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Ubah Alamat Pengiriman',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: TextField(
          controller: tempController,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Tuliskan alamat pengantaran...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, tempController.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.darkGreen),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _addressController.text = result;
      });
    }
  }

  Future<void> _handlePlaceOrder() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) {
      Helpers.showErrorSnackbar(context, 'Keranjang belanja kosong.');
      return;
    }

    final orderProvider = context.read<OrderProvider>();
    final selectedCode = _paymentOptions.firstWhere(
      (p) => p['name'] == _paymentMethod,
      orElse: () => {'code': 'cash'},
    )['code'] as String;

    final newOrder = await orderProvider.createOrder(
      items: cart.toOrderItems(),
      deliveryType: 'Delivery',
      deliveryAddress: '${_nameController.text.trim()} - ${_addressController.text.trim()}',
      paymentMethod: selectedCode,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (!mounted) return;

    if (newOrder != null) {
      cart.clearCart();
      Helpers.showSuccessSnackbar(context, 'Pesanan berhasil dibuat: ${newOrder.orderNumber}');
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.customerOrderDetail,
        arguments: newOrder,
      );
    } else {
      Helpers.showErrorSnackbar(
        context,
        orderProvider.errorMessage ?? 'Gagal membuat pesanan.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final totalPayment = cart.totalPrice + _shippingFee;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 3-Step Stepper Progress Bar (Screen 8 Reference)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStepCircle(
                    isCompleted: true,
                    isActive: false,
                    label: 'Alamat',
                  ),
                  _buildStepLine(isCompleted: true),
                  _buildStepCircle(
                    isCompleted: false,
                    isActive: true,
                    label: 'Pembayaran',
                  ),
                  _buildStepLine(isCompleted: false),
                  _buildStepCircle(
                    isCompleted: false,
                    isActive: false,
                    label: 'Konfirmasi',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Section 1: Alamat Pengiriman (Screen 8 Reference)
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Alamat Pengiriman',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      GestureDetector(
                        onTap: _editAddressDialog,
                        child: const Text(
                          'Ubah',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _nameController.text,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _addressController.text,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMedium,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Section 2: Metode Pembayaran (Screen 8 Reference)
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
                    'Metode Pembayaran',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ..._paymentOptions.map((opt) {
                    final isSelected = _paymentMethod == opt['name'];
                    return GestureDetector(
                      onTap: () => setState(() => _paymentMethod = opt['name'] as String),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.cream.withValues(alpha: 0.35) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? AppColors.darkGreen : AppColors.border,
                            width: isSelected ? 1.4 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                              color: isSelected ? AppColors.darkGreen : AppColors.textLight,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              opt['icon'] as IconData,
                              color: AppColors.darkGreen,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                opt['name'] as String,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: AppColors.textDark,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.textLight, size: 18),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Section 3: Ringkasan Belanja (Screen 8 Reference)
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
                    'Ringkasan Belanja',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal',
                        style: TextStyle(fontSize: 13, color: AppColors.textMedium),
                      ),
                      Text(
                        Helpers.formatCurrency(cart.totalPrice),
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Ongkos Kirim',
                        style: TextStyle(fontSize: 13, color: AppColors.textMedium),
                      ),
                      Text(
                        Helpers.formatCurrency(_shippingFee),
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.0),
                    child: Divider(color: AppColors.border, thickness: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        Helpers.formatCurrency(totalPayment),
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

            // Button: "Bayar Sekarang" (Screen 8 Reference)
            CustomButton(
              text: 'Bayar Sekarang',
              isLoading: orderProvider.isLoading,
              onPressed: _handlePlaceOrder,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCircle({
    required bool isCompleted,
    required bool isActive,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? AppColors.darkGreen
                : (isActive ? Colors.white : AppColors.inputFill),
            border: Border.all(
              color: (isCompleted || isActive) ? AppColors.darkGreen : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? AppColors.darkGreen : Colors.transparent,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: (isCompleted || isActive) ? FontWeight.w700 : FontWeight.w500,
            color: (isCompleted || isActive) ? AppColors.textDark : AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine({required bool isCompleted}) {
    return Container(
      width: 44,
      height: 2,
      margin: const EdgeInsets.only(bottom: 18),
      color: isCompleted ? AppColors.darkGreen : AppColors.border,
    );
  }
}
