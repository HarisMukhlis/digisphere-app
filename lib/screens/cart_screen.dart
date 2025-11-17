// lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/models/product_model.dart'; 
import 'package:digisphere_app/utils/helpers.dart'; 
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// Impor CheckoutScreen untuk navigasi
import 'package:digisphere_app/screens/checkout_screen.dart'; 
// Impor ProductDetailScreen untuk navigasi saat klik item di keranjang
import 'package:digisphere_app/screens/product_detail_screen.dart';


// Ini seharusnya dikelola oleh state management (Provider, BLoC, Riverpod)
// Untuk simulasi, kita buat sebagai variabel global sementara
// Jika kamu menggunakan state management, pindahkan logika ini ke sana.
List<CartItem> globalCartItems = []; 

// Fungsi global untuk menambah item ke keranjang (simulasi)
// Ini juga seharusnya ada di dalam CartProvider/Service
void globalAddToCart(ProductModel product, int quantity) {
  final existingItemIndex = globalCartItems.indexWhere((item) => item.product.id == product.id);
  if (existingItemIndex != -1) {
    globalCartItems[existingItemIndex].quantity += quantity;
  } else {
    globalCartItems.add(CartItem(product: product, quantity: quantity));
  }
  // Di sini kamu bisa memanggil callback untuk update UI di MainScreenController jika perlu (misalnya badge)
  // Atau jika pakai Provider, panggil notifyListeners().
}

int getGlobalCartItemCount() {
  return globalCartItems.fold(0, (sum, item) => sum + item.quantity);
}


class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartScreen extends StatefulWidget {
  final UserModel? currentUser;
  final VoidCallback onProceedToCheckout; 
  final Function(int) onCartUpdated; // Callback untuk update badge di MainScreenController

  const CartScreen({
    super.key, 
    this.currentUser, 
    required this.onProceedToCheckout,
    required this.onCartUpdated, // Tambahkan ini
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  
  void _updateQuantity(CartItem item, int change) {
    setState(() {
      final itemIndex = globalCartItems.indexWhere((cartItem) => cartItem.product.id == item.product.id);
      if (itemIndex != -1) {
        globalCartItems[itemIndex].quantity += change;
        if (globalCartItems[itemIndex].quantity <= 0) {
          globalCartItems.removeAt(itemIndex);
        }
      }
    });
    widget.onCartUpdated(getGlobalCartItemCount()); // Update badge
  }

  void _removeItem(CartItem item) {
    setState(() {
      globalCartItems.removeWhere((cartItem) => cartItem.product.id == item.product.id);
    });
    widget.onCartUpdated(getGlobalCartItemCount()); // Update badge
     ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.product.name} removed from cart.'), backgroundColor: AppColors.priceRed),
    );
  }

  double get _subtotal {
    return globalCartItems.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  void _handleProceedToCheckout() {
    if (widget.currentUser == null) {
      widget.onProceedToCheckout(); // Ini akan trigger navigasi ke AuthScreen dari MainScreenController
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CheckoutScreen()),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    // Panggil onCartUpdated setiap kali build untuk memastikan badge sinkron
    // Ini kurang ideal, lebih baik di-trigger saat ada perubahan keranjang saja
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (mounted) { // Pastikan widget masih ada di tree
           widget.onCartUpdated(getGlobalCartItemCount());
       }
    });


    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        elevation: 0.5,
        // Tombol back otomatis ada jika ini bukan root screen
      ),
      body: Column(
        children: [
          Expanded(
            child: globalCartItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(FontAwesomeIcons.cartArrowDown, size: 60, color: AppColors.iconGrey),
                          const SizedBox(height: 20),
                          Text('Your cart is empty.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.secondaryText)),
                          const SizedBox(height: 8),
                          const Text(
                            'Looks like you haven\'t added anything to your cart yet. Start browsing to find amazing assets!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.secondaryText, fontSize: 15, height: 1.4),
                          ),
                           const SizedBox(height: 20),
                           ElevatedButton.icon(
                             icon: const Icon(Icons.search, size: 20),
                             label: const Text('Browse Assets'),
                             onPressed: () {
                               // Navigasi ke browse screen (asumsi ada di tab ke-1 di MainScreenController)
                               // Ini perlu cara yang lebih baik jika MainScreenController tidak langsung diakses
                               // Untuk sekarang, kita pop saja, biarkan user klik tab browse
                               if (Navigator.canPop(context)) Navigator.pop(context);
                             },
                             style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                           )
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: globalCartItems.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final cartItem = globalCartItems[index];
                      return InkWell(
                        onTap: () {
                           Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(productId: cartItem.product.id),
                              ),
                            );
                        },
                        child: Card(
                          elevation: 1,
                          margin: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 72, 
                                  height: 72,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.grey.shade100,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: CachedNetworkImage(
                                      imageUrl: cartItem.product.images.isNotEmpty ? cartItem.product.images[0] : "https://placehold.co/80x80/cccccc/999999?text=N/A",
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                                      errorWidget: (context, url, error) => const Center(child: Icon(FontAwesomeIcons.image, color: AppColors.iconGrey)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cartItem.product.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Text('By ${cartItem.product.creatorUsername}', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                                      const SizedBox(height: 6),
                                      Text(formatIDR(cartItem.product.price), style: const TextStyle(color: AppColors.priceRed, fontWeight: FontWeight.bold, fontSize: 16)),
                                    ],
                                  ),
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(FontAwesomeIcons.trashCan, size: 16, color: AppColors.secondaryText),
                                      onPressed: () => _removeItem(cartItem),
                                      tooltip: 'Remove item',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () => _updateQuantity(cartItem, -1),
                                          borderRadius: BorderRadius.circular(15),
                                          child: Container(
                                            width: 30, height: 30,
                                            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade200),
                                            child: const Icon(FontAwesomeIcons.minus, size: 12, color: AppColors.secondaryText),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                          child: Text(cartItem.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                                        ),
                                        InkWell(
                                          onTap: () => _updateQuantity(cartItem, 1),
                                          borderRadius: BorderRadius.circular(15),
                                          child: Container(
                                             width: 30, height: 30,
                                            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade200),
                                            child: const Icon(FontAwesomeIcons.plus, size: 12, color: AppColors.secondaryText),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (globalCartItems.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    spreadRadius: 0,
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  )
                ]
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(fontSize: 16, color: AppColors.secondaryText)),
                      Text(formatIDR(_subtotal), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const Divider(height: 24, thickness: 0.5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(formatIDR(_subtotal), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.priceRed)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _handleProceedToCheckout,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50), 
                    ),
                    child: const Text('Proceed to Checkout'),
                  )
                ],
              ),
            )
        ],
      ),
    );
  }
}