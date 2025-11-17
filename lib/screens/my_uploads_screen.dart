// lib/screens/my_uploads_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/product_model.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/services/api_service.dart';
import 'package:digisphere_app/widgets/product_card.dart'; // Assuming you want to reuse this
// Or create a custom list item widget for "My Uploads" if needed
// import 'package:digisphere_app/widgets/my_upload_list_item.dart';
import 'package:digisphere_app/screens/product_detail_screen.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MyUploadsScreen extends StatefulWidget {
  final UserModel currentUser; // The logged-in creator

  const MyUploadsScreen({super.key, required this.currentUser});

  @override
  State<MyUploadsScreen> createState() => _MyUploadsScreenState();
}

class _MyUploadsScreenState extends State<MyUploadsScreen> {
  final ApiService _apiService = ApiService();
  List<ProductModel> _uploadedProducts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.currentUser.role == 'creator') {
      _fetchMyUploads();
    } else {
      // Should not happen if navigation is correct, but as a fallback:
      setState(() {
        _isLoading = false;
        _error = "You must be a creator to view uploads.";
      });
    }
  }

  Future<void> _fetchMyUploads() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Fetch products filtered by the current creator's username
      final products = await _apiService.getProducts(
        creatorUsername: widget.currentUser.username,
        limit: 50, // Fetch a decent number of their uploads
        sortBy: 'updatedAt', // Show most recently updated first
        sortOrder: 'desc',
      );
      if (mounted) {
        setState(() {
          _uploadedProducts = products;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching my uploads: $e");
      if (mounted) {
        setState(() {
          _error = "Could not load your uploaded assets. Please try again.";
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToProductDetail(String productId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          productId: productId,
          currentUser: widget.currentUser, // Pass current user for edit/delete options
        ),
      ),
    ).then((result) {
      // If ProductDetailScreen pops with 'true' (e.g., after delete or update), refresh list
      if (result == true) {
        _fetchMyUploads();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Uploads'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchMyUploads,
        color: AppColors.accent,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accent));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!, style: const TextStyle(color: AppColors.priceRed, fontSize: 16), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
                onPressed: _fetchMyUploads,
              )
            ],
          ),
        ),
      );
    }
    if (_uploadedProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(FontAwesomeIcons.cloudArrowUp, size: 60, color: AppColors.iconGrey),
              const SizedBox(height: 20),
              Text('No assets uploaded yet.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.secondaryText)),
              const SizedBox(height: 8),
              const Text(
                'Start uploading your digital creations to share them with the world!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.secondaryText, fontSize: 15, height: 1.4),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_circle_outline, size: 20),
                label: const Text('Upload Your First Asset'),
                onPressed: () {
                  // Navigate to UploadAssetScreen
                  // Ensure currentCreatorId is passed correctly from MainScreenController or ProfileScreen
                  Navigator.pushNamed(context, '/upload_asset'); // Assuming you have a named route
                  // Or directly:
                  // Navigator.push(context, MaterialPageRoute(builder: (context) => UploadAssetScreen(currentCreatorId: widget.currentUser.uid))).then((_){_fetchMyUploads();});
                },
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
              )
            ],
          ),
        ),
      );
    }

    // Display products in a GridView
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72, // Adjust as needed for ProductCard
      ),
      itemCount: _uploadedProducts.length,
      itemBuilder: (context, index) {
        final product = _uploadedProducts[index];
        return ProductCard(
          product: product,
          onTap: () => _navigateToProductDetail(product.id),
          // No direct "Add to Cart" for your own uploads usually
          // onAddToCart: null,
        );
      },
    );
  }
}
