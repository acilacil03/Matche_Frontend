import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_utils.dart';
import '../../widgets/common_widgets.dart';

class DetailProductScreen extends StatefulWidget {
  final ProductModel product;
  const DetailProductScreen({super.key, required this.product});

  @override
  State<DetailProductScreen> createState() => _DetailProductScreenState();
}

class _DetailProductScreenState extends State<DetailProductScreen> {
  int _quantity = 1;
  bool _isFavorite = false;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _increment() {
    setState(() {
      _quantity++;
    });
  }

  void _decrement() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  void _handleAddToCart() {
    context.read<CartProvider>().addItem(
          widget.product,
          quantity: _quantity,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        );

    Helpers.showSuccessSnackbar(
      context,
      '$_quantity x ${widget.product.name} berhasil ditambahkan ke keranjang!',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Large Hero Product Image (Screen 6 Reference)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.48,
            child: widget.product.imageUrl != null && widget.product.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: widget.product.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: AppColors.cream),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.cream,
                      child: const Center(
                        child: Icon(Icons.local_cafe_rounded, size: 64, color: AppColors.sageGreen),
                      ),
                    ),
                  )
                : Container(
                    color: AppColors.cream,
                    child: const Center(
                      child: Icon(Icons.local_cafe_rounded, size: 64, color: AppColors.sageGreen),
                    ),
                  ),
          ),

          // Floating Top Bar: Circular Back Button & Heart Button
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark, size: 20),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isFavorite = !_isFavorite;
                        });
                        Helpers.showInfoSnackbar(
                          context,
                          _isFavorite ? 'Disimpan ke menu favorit' : 'Dihapus dari menu favorit',
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                          color: _isFavorite ? AppColors.error : AppColors.textDark,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Sheet Card (Screen 6 Reference)
          Positioned(
            top: screenHeight * 0.44,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product Title (Large bold)
                          Text(
                            widget.product.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Price
                          Text(
                            Helpers.formatCurrency(widget.product.price),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Rating Row: ★ 4.8 (12k reviews)
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: AppColors.gold, size: 20),
                              const SizedBox(width: 4),
                              const Text(
                                '4.8',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(12k reviews)',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Description
                          Text(
                            widget.product.description != null && widget.product.description!.isNotEmpty
                                ? widget.product.description!
                                : 'Premium matcha with fresh milk, perfect for your day.',
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textMedium,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Catatan Khusus
                          TextField(
                            controller: _notesController,
                            style: const TextStyle(fontSize: 13, color: AppColors.textDark),
                            decoration: InputDecoration(
                              hintText: 'Notes: Less sugar, extra ice, dll. (Opsional)',
                              filled: true,
                              fillColor: AppColors.inputFill,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Quantity Stepper: [-] 1 [+]
                          Row(
                            children: [
                              const Text(
                                'Quantity',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.inputFill,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildQtyBtn(Icons.remove, _decrement),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 14),
                                      child: Text(
                                        '$_quantity',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                    _buildQtyBtn(Icons.add, _increment),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  // Full Width "Add to Cart" Pill Button (Screen 6 Reference)
                  CustomButton(
                    text: 'Add to Cart',
                    onPressed: _handleAddToCart,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 16, color: AppColors.textDark),
      ),
    );
  }
}
