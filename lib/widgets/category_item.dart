// lib/widgets/category_item.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:digisphere_app/models/category_model.dart'; // Impor model kategori

class CategoryItem extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const CategoryItem({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Style dari HTML: bg-gray-50, rounded-xl, p-3
    // Icon container: w-10 h-10, rounded-lg, mb-2
    // Text: text-xs, font-medium, text-center
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0), // rounded-xl
      child: Container(
        padding: const EdgeInsets.all(12.0), // p-3 (Tailwind p-3 is 0.75rem = 12px)
        decoration: BoxDecoration(
          color: Colors.grey.shade50, // bg-gray-50
          borderRadius: BorderRadius.circular(12.0),
          // Efek hover bisa ditambahkan dengan MouseRegion atau InkWell highlight/splash color
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 40, // w-10 (Tailwind w-10 is 2.5rem = 40px)
              height: 40, // h-10
              margin: const EdgeInsets.only(bottom: 8.0), // mb-2
              decoration: BoxDecoration(
                color: category.backgroundColor, // Warna dari model
                borderRadius: BorderRadius.circular(8.0), // rounded-lg
              ),
              child: Icon(
                category.icon,
                color: category.iconColor, // Warna dari model
                size: 20, // Sesuaikan ukuran ikon
              ),
            ),
            Flexible( // Menggunakan Flexible agar teks tidak overflow jika terlalu panjang
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12, // text-xs
                  fontWeight: FontWeight.w500, // font-medium
                  color: Color(0xFF1D1D1F), // primaryTextColor
                ),
                maxLines: 2, // Batasi jumlah baris jika nama kategori panjang
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}