// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:digisphere_app/models/product_model.dart'; // Ganti path impor
import 'package:digisphere_app/models/user_model.dart';   // Ganti path impor
import 'package:cached_network_image/cached_network_image.dart';
import 'package:digisphere_app/utils/helpers.dart'; // Ganti path impor
import 'package:digisphere_app/utils/app_colors.dart'; // Ganti path impor

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart; // Dibuat opsional

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAddToCart, // Opsional
  });

  @override
  Widget build(BuildContext context) {
    // Mencoba mengambil data kreator dari dummy data berdasarkan username
    // Di aplikasi nyata, ini bisa didapat dari ProductModel jika di-denormalisasi,
    // atau melalui query/state management.
    final creator = dummyCreatorsData[product.creatorUsername];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Card(
        elevation: 1.0, // Sedikit shadow
        clipBehavior: Clip.antiAlias, // Agar ClipRRect bekerja dengan baik pada Card
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      // Warna gradient placeholder jika gambar tidak ada
                      gradient: product.id == "1"
                          ? const LinearGradient(colors: [Color(0xFFE0E7FF), Color(0xFFA777E3)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                          : const LinearGradient(colors: [Color(0xFFD1FAE5), Color(0xFF6EE7B7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: product.images.isNotEmpty ? product.images[0] : "https://placehold.co/300x200/cccccc/999999?text=No+Image",
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2.0, color: AppColors.accent)),
                      errorWidget: (context, url, error) => const Center(child: Icon(FontAwesomeIcons.image, color: Colors.grey, size: 40)),
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (creator != null && creator.avatarUrl != null && creator.avatarUrl!.isNotEmpty)
                            ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: creator.avatarUrl!,
                                width: 16,
                                height: 16,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(width: 16, height: 16, color: Colors.grey.shade300),
                                errorWidget: (context, url, error) => Container(
                                  width: 16, height: 16,
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade400),
                                  child: const Icon(FontAwesomeIcons.user, size: 8, color: Colors.white),
                                ),
                              ),
                            )
                          else
                            Container(
                              width: 16, height: 16,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade400),
                              child: const Icon(FontAwesomeIcons.user, size: 8, color: Colors.white),
                            ),
                          const SizedBox(width: 6),
                          Text(
                            product.creatorUsername,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatIDR(product.price),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.priceRed),
                          ),
                          if (product.originalPrice != null && product.originalPrice! > product.price)
                            Text(
                              formatIDR(product.originalPrice!),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.secondaryText,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                      if (onAddToCart != null) // Hanya tampilkan jika callback diberikan
                        IconButton(
                          icon: const Icon(FontAwesomeIcons.cartPlus, color: AppColors.accent, size: 20),
                          onPressed: onAddToCart,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
