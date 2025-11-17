// lib/screens/creator_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/models/product_model.dart';
import 'package:digisphere_app/widgets/product_card.dart'; // Asumsi ProductCard sudah ada
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/screens/product_detail_screen.dart'; // Untuk navigasi
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';


class CreatorProfileScreen extends StatefulWidget {
  final String username; // Username kreator, e.g. "@designpro"
  const CreatorProfileScreen({super.key, required this.username});

  @override
  State<CreatorProfileScreen> createState() => _CreatorProfileScreenState();
}

class _CreatorProfileScreenState extends State<CreatorProfileScreen> {
  UserModel? _creator;
  List<ProductModel> _creatorProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCreatorData();
  }

  void _loadCreatorData() {
    setState(() { _isLoading = true; });
    // Simulasi pengambilan data kreator dan produknya
    Future.delayed(const Duration(milliseconds: 300), () {
      final foundCreator = dummyCreatorsData[widget.username];
      if (foundCreator != null) {
        final products = dummyProductsData.values
            .where((p) => p.creatorUsername == widget.username)
            .toList();
        setState(() {
          _creator = foundCreator;
          _creatorProducts = products;
          _isLoading = false;
        });
      } else {
        setState(() { _isLoading = false; });
      }
    });
  }
  
  void _navigateToProductDetail(String productId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(productId: productId),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_creator?.name ?? widget.username),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _creator == null
              ? const Center(child: Text('Creator not found.'))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Creator Info Header
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: AppColors.accentLight,
                              backgroundImage: _creator!.avatarUrl != null && _creator!.avatarUrl!.isNotEmpty
                                  ? CachedNetworkImageProvider(_creator!.avatarUrl!)
                                  : null,
                              child: _creator!.avatarUrl == null || _creator!.avatarUrl!.isEmpty
                                  ? Text(
                                      _creator!.name.isNotEmpty ? _creator!.name[0].toUpperCase() : 'C',
                                      style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            Text(_creator!.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                            Text(_creator!.username, style: const TextStyle(fontSize: 16, color: AppColors.secondaryText)),
                            if (_creator!.memberSince != null)
                              Text(
                                'Member since ${DateFormat.yMMMM().format(_creator!.memberSince!)}', // Format tanggal
                                style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                              ),
                            const SizedBox(height: 8),
                             Text(
                              '${_creator!.followers ?? 0} followers', // Tampilkan followers jika ada
                              style: const TextStyle(fontSize: 14, color: AppColors.secondaryText),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              icon: const Icon(FontAwesomeIcons.userPlus, size: 16),
                              label: const Text('Follow'),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Followed ${_creator!.name}! (Simulated)')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10)
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_creator!.bio != null && _creator!.bio!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('About ${_creator!.name}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Text(_creator!.bio!, style: const TextStyle(fontSize: 15, color: AppColors.secondaryText, height: 1.4)),
                            ],
                          ),
                        ),
                      
                      const Divider(height: 32),

                      // Creator's Products
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Products by ${_creator!.name} (${_creatorProducts.length})',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _creatorProducts.isEmpty
                          ? const Center(child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 30.0),
                            child: Text('This creator has no products yet.', style: TextStyle(color: AppColors.secondaryText)),
                          ))
                          : GridView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.75,
                              ),
                              itemCount: _creatorProducts.length,
                              itemBuilder: (context, index) {
                                final product = _creatorProducts[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () => _navigateToProductDetail(product.id),
                                );
                              },
                            ),
                      const SizedBox(height: 24), // Padding bawah
                    ],
                  ),
                ),
    );
  }
}