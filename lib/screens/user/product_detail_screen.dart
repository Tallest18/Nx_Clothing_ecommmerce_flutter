import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/product_model.dart';
import '../../models/order_model.dart';
import '../../models/cart_item_model.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  String? _selectedColor;
  String? _selectedSize;
  bool _isFav = false;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.product.colors.isNotEmpty) {
      _selectedColor = widget.product.colors.first;
    }
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
    _loadFav();
  }

  Future<void> _loadFav() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final isFav = await ref
        .read(productServiceProvider)
        .isFavorite(user.uid, widget.product.id);
    if (mounted) setState(() => _isFav = isFav);
  }

  Future<void> _toggleFav() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    await ref
        .read(productServiceProvider)
        .toggleFavorite(user.uid, widget.product.id);
    setState(() => _isFav = !_isFav);
  }

  Future<void> _addToCart() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    if (_selectedColor == null || _selectedSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select color and size')));
      return;
    }
    await ref.read(productServiceProvider).addToCart(user.uid, {
      'productId': widget.product.id,
      'productName': widget.product.name,
      'productImage': widget.product.imageUrls.isNotEmpty
          ? widget.product.imageUrls.first
          : '',
      'price': widget.product.price,
      'quantity': 1,
      'selectedColor': _selectedColor,
      'selectedSize': _selectedSize,
      'category': widget.product.category,
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to cart!')));
  }

  void _buyNow() {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    if (_selectedColor == null || _selectedSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select color and size')));
      return;
    }
    _showOrderDialog();
  }

  void _showOrderDialog() {
    final paymentMethods = ref.read(paymentMethodsStreamProvider).value ?? [];
    String? selectedPaymentId =
        paymentMethods.isNotEmpty ? paymentMethods.first.id : null;
    final addressCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Confirm Your Order'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Product Name: ${widget.product.name}'),
                const Text('Quantity: 1'),
                Text('Selected Color: $_selectedColor'),
                Text('Selected Size: $_selectedSize'),
                Text(
                    'Total Price: \$${(widget.product.price * 1.019).toStringAsFixed(2)}'),
                const SizedBox(height: 16),
                const Text('Select Payment Method',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (paymentMethods.isEmpty)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CartScreen()));
                    },
                    child: const Text('No Payment Methods Available\nClick Here to Add'),
                  )
                else
                  ...paymentMethods.map((pm) => RadioListTile<String>(
                        value: pm.id,
                        groupValue: selectedPaymentId,
                        onChanged: (v) =>
                            setDialogState(() => selectedPaymentId = v),
                        title: Text(pm.displayName),
                        subtitle: Text('Balance: \$${pm.balance.toStringAsFixed(2)}'),
                        contentPadding: EdgeInsets.zero,
                      )),
                const SizedBox(height: 12),
                const Text('Add your Delivery Address',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(
                      hintText: 'Enter your address'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (selectedPaymentId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Select a payment method')));
                  return;
                }
                if (addressCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter delivery address')));
                  return;
                }
                final user = ref.read(currentUserProvider)!;
                final totalPrice = widget.product.price * 1.019;
                final paid = await ref.read(paymentServiceProvider).processPayment(
                      paymentMethodId: selectedPaymentId!,
                      amount: totalPrice,
                    );
                if (!paid) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Insufficient funds!')));
                  }
                  return;
                }
                final order = OrderModel(
                  id: '',
                  userId: user.uid,
                  userName: user.name,
                  productId: widget.product.id,
                  productName: widget.product.name,
                  productImage: widget.product.imageUrls.isNotEmpty
                      ? widget.product.imageUrls.first
                      : '',
                  totalPrice: totalPrice,
                  quantity: 1,
                  selectedColor: _selectedColor!,
                  selectedSize: _selectedSize!,
                  deliveryAddress: addressCtrl.text.trim(),
                  paymentMethod: selectedPaymentId!,
                  status: 'pending',
                  createdAt: DateTime.now(),
                );
                await ref.read(orderServiceProvider).placeOrder(order);
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order placed successfully!')));
                }
              },
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      case 'purple':
        return Colors.purple;
      case 'yellow':
        return Colors.yellow;
      case 'orange':
        return Colors.orange;
      case 'grey':
      case 'gray':
        return Colors.grey;
      case 'pink':
        return Colors.pink;
      case 'lightblue':
      case 'light blue':
        return Colors.lightBlue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final cartCount = ref.watch(cartCountProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detail Product'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CartScreen())),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text('$cartCount',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10)),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Image Gallery ─────────────────────────────────────
                  SizedBox(
                    height: 280,
                    child: product.imageUrls.isNotEmpty
                        ? PageView.builder(
                            onPageChanged: (i) =>
                                setState(() => _currentImageIndex = i),
                            itemCount: product.imageUrls.length,
                            itemBuilder: (_, i) => CachedNetworkImage(
                              imageUrl: product.imageUrls[i],
                              fit: BoxFit.contain,
                              placeholder: (_, __) =>
                                  const Center(child: CircularProgressIndicator()),
                              errorWidget: (_, __, ___) => const Center(
                                  child: Icon(Icons.image, size: 80)),
                            ),
                          )
                        : const Center(child: Icon(Icons.image, size: 80)),
                  ),

                  // ─── Page Indicator ────────────────────────────────────
                  if (product.imageUrls.length > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        product.imageUrls.length,
                        (i) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _currentImageIndex ? 16 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _currentImageIndex
                                ? Colors.black
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ─── Name & Fav ──────────────────────────────────
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(product.brand,
                                      style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 12)),
                                  Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: Colors.amber, size: 14),
                                      Text(
                                          ' ${product.rating.toStringAsFixed(1)}(${product.reviewCount})'),
                                    ],
                                  ),
                                  Text(product.name,
                                      style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                _isFav ? Icons.favorite : Icons.favorite_border,
                                color: _isFav ? Colors.red : Colors.grey,
                              ),
                              onPressed: _toggleFav,
                            ),
                          ],
                        ),
                        Text('\$${product.price.toStringAsFixed(1)}',
                            style: const TextStyle(
                                color: AppTheme.priceColor,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Text(product.description,
                            style: TextStyle(
                                color: Colors.grey.shade600, fontSize: 13)),
                        const SizedBox(height: 16),

                        // ─── Color & Size ────────────────────────────────
                        Row(
                          children: [
                            // Colors
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Color',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: product.colors.map((c) {
                                      final isSelected = _selectedColor == c;
                                      return GestureDetector(
                                        onTap: () =>
                                            setState(() => _selectedColor = c),
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: _parseColor(c),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected
                                                  ? Colors.black
                                                  : Colors.transparent,
                                              width: 2,
                                            ),
                                          ),
                                          child: isSelected
                                              ? const Icon(Icons.check,
                                                  color: Colors.white, size: 16)
                                              : null,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                            // Sizes
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Size',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: product.sizes.map((s) {
                                      final isSelected = _selectedSize == s;
                                      return GestureDetector(
                                        onTap: () =>
                                            setState(() => _selectedSize = s),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.black
                                                : Colors.grey.shade200,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(s,
                                              style: TextStyle(
                                                  color: isSelected
                                                      ? Colors.white
                                                      : Colors.black,
                                                  fontWeight: FontWeight.w500)),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Bottom Buttons ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 8,
                    offset: const Offset(0, -2))
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _addToCart,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: const Text('ADD TO CART'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.black),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _buyNow,
                    child: const Text('BUY NOW'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
