// lib/widgets/featured_product_list_item.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/product_model.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/utils/helpers.dart'; // Untuk formatIDR
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class FeaturedProductListItem extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const FeaturedProductListItem({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Mirip dengan style di HTML: bg-gray-50, rounded-xl, p-3, flex items-center
    // Gambar: w-16 h-16, gradient, rounded-lg, mr-3
    // Teks: font-medium text-sm, text-gray-400 text-xs, text-gray-500 text-xs
    // Harga: font-semibold text-sm
    // Rating: fas fa-star text-yellow-400 text-xs

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Card(
        elevation: 0.8,
        margin: const EdgeInsets.symmetric(vertical: 6.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
          // side: BorderSide(color: Colors.grey.shade200, width: 0.5), // Opsional border
        ),
        color: AppColors.cardBackground, // Dulu bg-gray-50, sekarang pakai cardBackground
        child: Padding(
          padding: const EdgeInsets.all(12.0), // p-3
          child: Row(
            children: [
              // Product Image Thumbnail
              Container(
                width: 64, // w-16
                height: 64, // h-16
                margin: const EdgeInsets.only(right: 12.0), // mr-3
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0), // rounded-lg
                  // Contoh gradient, bisa disesuaikan atau ambil dari data produk jika ada
                  gradient: product.id == "3"
                      ? const LinearGradient(colors: [Color(0xFFF3E8FF), Color(0xFFE9D5FF)], begin: Alignment.topLeft, end: Alignment.bottomRight) // purple-100 to pink-100 like
                      : const LinearGradient(colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)], begin: Alignment.topLeft, end: Alignment.bottomRight), // blue-100 to cyan-100 like
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: product.images.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.images[0],
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                          errorWidget: (context, url, error) => const Center(child: Icon(FontAwesomeIcons.photoFilm, size: 24, color: AppColors.secondaryText)),
                        )
                      : const Center(child: Icon(FontAwesomeIcons.photoFilm, size: 24, color: AppColors.secondaryText)),
                ),
              ),
              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryText), // font-medium text-sm
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'by ${product.creatorUsername}',
                      style: const TextStyle(fontSize: 11, color: AppColors.secondaryText), // text-gray-400 text-xs
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.description.length > 50 ? '${product.description.substring(0, 50)}...' : product.description, // Ambil sebagian deskripsi
                      style: const TextStyle(fontSize: 12, color: AppColors.secondaryText), // text-gray-500 text-xs
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Price and Rating
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    formatIDR(product.price),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryText), // font-semibold text-sm
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(FontAwesomeIcons.solidStar, color: Colors.amber, size: 12), // text-yellow-400 text-xs
                      const SizedBox(width: 4),
                      Text(
                        product.rating.toString(),
                        style: const TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}