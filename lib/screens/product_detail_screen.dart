// lib/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/product_model.dart';
import 'package:digisphere_app/models/user_model.dart'; // To check current user
import 'package:digisphere_app/services/api_service.dart';
import 'package:digisphere_app/utils/helpers.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/screens/cart_screen.dart';
import 'package:digisphere_app/screens/upload_asset_screen.dart'; // For navigation to edit
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:digisphere_app/screens/creator_profile_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final UserModel? currentUser; // Pass the currently logged-in user

  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.currentUser,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiService _apiService = ApiService();
  ProductModel? _product;
  bool _isLoading = true;
  String? _error;
  String? _selectedImageUrl;
  bool _isWishlisted = false;
  bool _isOwner = false;
  bool _isDeleting = false; // To show loading state for delete

  @override
  void initState() {
    super.initState();
    print("[ProductDetailScreen] initState for productId: ${widget.productId}. CurrentUser passed: ${widget.currentUser?.email}");
    _loadProductData();
  }

  Future<void> _loadProductData() async {
    print("[ProductDetailScreen] _loadProductData: Starting...");
    setState(() {
      _isLoading = true;
      _error = null;
      _isOwner = false;
    });
    try {
      final productData = await _apiService.getProductDetail(widget.productId);
      if (mounted) {
        setState(() {
          _product = productData;
          if (_product != null) {
            print("[ProductDetailScreen] Product loaded: ${_product!.name}, CreatorID: ${_product!.creatorId}");
            print("[ProductDetailScreen] Current logged-in UserID: ${widget.currentUser?.uid}");
            if (_product!.images.isNotEmpty) {
              _selectedImageUrl = _product!.images[0];
            }
            if (widget.currentUser != null && _product!.creatorId == widget.currentUser!.uid) {
              _isOwner = true;
              print("[ProductDetailScreen] User IS the owner.");
            } else {
              print("[ProductDetailScreen] User IS NOT the owner. Product Creator: ${_product!.creatorId}, Current User: ${widget.currentUser?.uid}");
            }
          } else {
            print("[ProductDetailScreen] Product data is null from API.");
            _error = "Product not found or could not be loaded.";
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      print("[ProductDetailScreen] _loadProductData: Error loading product detail: $e");
      if (mounted) {
        setState(() {
          _error = "Could not load product details. Please try again.";
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToEditScreen() {
    if (_product == null || widget.currentUser == null || _isDeleting) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UploadAssetScreen(
          existingProduct: _product,
          currentCreatorId: widget.currentUser!.uid,
        ),
      ),
    ).then((updatedProduct) {
      if (updatedProduct is ProductModel || updatedProduct == true) {
        print("[ProductDetailScreen] Product was updated, reloading data.");
        _loadProductData();
      }
    });
  }

  Future<void> _confirmDeleteProduct() async {
    if (_product == null || !_isOwner || _isDeleting) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text('Are you sure you want to delete "${_product!.name}"? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.priceRed),
              child: const Text('Delete'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      _deleteProduct();
    }
  }

  Future<void> _deleteProduct() async {
    if (_product == null || !_isOwner || _isDeleting) return;
    setState(() => _isDeleting = true);

    try {
      bool success = await _apiService.deleteProduct(_product!.id);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${_product!.name}" deleted successfully.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop(true); // Pop screen and signal success (e.g., to refresh previous list)
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete product. Please try again.'), backgroundColor: AppColors.priceRed),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting product: ${e.toString().replaceFirst("Exception: ","")}'), backgroundColor: AppColors.priceRed),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }


  void _toggleWishlist() {
    setState(() { _isWishlisted = !_isWishlisted; });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isWishlisted ? 'Added to wishlist!' : 'Removed from wishlist.'),
        backgroundColor: _isWishlisted ? Colors.green : AppColors.secondaryText,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _addToCart() {
    if (_product != null) {
      final itemInCart = globalCartItems.indexWhere((item) => item.product.id == _product!.id);
      if (itemInCart != -1) {
        globalCartItems[itemInCart].quantity++;
      } else {
        globalCartItems.add(CartItem(product: _product!, quantity: 1));
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_product!.name} added to cart!'),
          backgroundColor: AppColors.accent,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print("[ProductDetailScreen] Build method: isLoading: $_isLoading, error: $_error, product: ${_product?.name}, isOwner: $_isOwner");
    return Scaffold(
      appBar: AppBar(
        title: Text(_product?.name ?? 'Product Detail', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_product != null && _isOwner && !_isDeleting)
            IconButton(
              icon: const Icon(FontAwesomeIcons.penToSquare, size: 18, color: AppColors.accent),
              tooltip: 'Edit Product',
              onPressed: _navigateToEditScreen,
            ),
          if (_product != null && _isOwner && !_isDeleting) // Show Delete button if owner
            IconButton(
              icon: const Icon(FontAwesomeIcons.trashCan, size: 18, color: AppColors.priceRed),
              tooltip: 'Delete Product',
              onPressed: _confirmDeleteProduct,
            ),
          if (_product != null && !_isOwner && !_isDeleting) // Show wishlist if not owner
            IconButton(
              icon: Icon(
                _isWishlisted ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart,
                color: _isWishlisted ? AppColors.priceRed : AppColors.iconGrey,
                size: 20,
              ),
              tooltip: _isWishlisted ? 'Remove from Wishlist' : 'Add to Wishlist',
              onPressed: _toggleWishlist,
            ),
          if (!_isDeleting) // Hide share if deleting
            IconButton(
              icon: const Icon(FontAwesomeIcons.shareNodes, size: 20, color: AppColors.iconGrey),
              tooltip: 'Share',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Share functionality (Not implemented)')),
                );
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: AbsorbPointer( // Prevent interaction while deleting
        absorbing: _isDeleting,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : _error != null
            ? Center(child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(_error!, style: const TextStyle(color: AppColors.priceRed, fontSize: 16), textAlign: TextAlign.center),
        ))
            : _product == null
            ? const Center(child: Text('Product not found. Please try again.', style: TextStyle(fontSize: 16, color: AppColors.secondaryText)))
            : Stack( // Use Stack to overlay loading indicator during delete
          children: [
            _buildProductDetailsView(),
            if (_isDeleting)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 16),
                      Text("Deleting product...", style: TextStyle(color: Colors.white, fontSize: 16)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: (_product != null && _error == null && !_isOwner && !_isDeleting)
          ? SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
          child: ElevatedButton.icon(
            icon: const Icon(FontAwesomeIcons.cartPlus, size: 18),
            label: Text('Add to Cart - ${formatIDR(_product!.price)}'),
            onPressed: _addToCart,
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Inter')
            ),
          ),
        ),
      )
          : null,
    );
  }

  Widget _buildProductDetailsView() {
    if (_product == null) {
      print("[ProductDetailScreen] _buildProductDetailsView: _product is null, returning empty SizedBox.");
      return const SizedBox.shrink();
    }
    print("[ProductDetailScreen] _buildProductDetailsView: Building details for ${_product!.name}");

    Widget imageWidget;
    if (_product!.images.isNotEmpty && _selectedImageUrl != null) {
      imageWidget = CachedNetworkImage(
        imageUrl: _selectedImageUrl!,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: Colors.grey.shade300,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent)),
        ),
        errorWidget: (context, url, error) {
          print("[ProductDetailScreen] CachedNetworkImage Error for URL: $url, Error: $error");
          return Container(
            color: Colors.grey.shade200,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(FontAwesomeIcons.triangleExclamation, size: 40, color: AppColors.priceRed),
                const SizedBox(height: 8),
                Text("Image Error", style: TextStyle(color: AppColors.priceRed.withOpacity(0.7), fontSize: 12)),
              ],
            ),
          );
        },
      );
    } else {
      imageWidget = Container(
        color: Colors.grey.shade200,
        child: const Center(child: Icon(FontAwesomeIcons.fileImage, size: 50, color: AppColors.iconGrey)),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageWidget,
              ),
            ),
          ),

          if (_product!.images.length > 1)
            Container(
              height: 80,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _product!.images.length,
                itemBuilder: (context, index) {
                  final imageUrl = _product!.images[index];
                  final isSelected = _selectedImageUrl == imageUrl;
                  return GestureDetector(
                    onTap: () => setState(() { _selectedImageUrl = imageUrl; }),
                    child: Container(
                      width: 70,
                      height: 70,
                      margin: EdgeInsets.only(right: index == _product!.images.length - 1 ? 0 : 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? AppColors.accent : Colors.grey.shade300,
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey.shade200),
                          errorWidget: (context, url, error) => const Icon(FontAwesomeIcons.image, color: AppColors.iconGrey, size: 20),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),

          Text(_product!.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryText)),
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => CreatorProfileScreen(username: _product!.creatorUsername)));
            },
            child: Text(
              'By ${_product!.creatorUsername}',
              style: const TextStyle(fontSize: 15, color: AppColors.accent, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(FontAwesomeIcons.solidStar, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              Text('${_product!.rating}', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: AppColors.primaryText)),
              const SizedBox(width: 8),
              const Text('•', style: TextStyle(color: AppColors.secondaryText)),
              const SizedBox(width: 8),
              Text('${_product!.sales} sales', style: const TextStyle(color: AppColors.secondaryText, fontSize: 15)),
              const SizedBox(width: 8),
              const Text('•', style: TextStyle(color: AppColors.secondaryText)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6)
                ),
                child: Text(_product!.category, style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(formatIDR(_product!.price), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: AppColors.priceRed)),
              if (_product!.originalPrice != null && _product!.originalPrice! > _product!.price)
                Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Text(
                    formatIDR(_product!.originalPrice!),
                    style: const TextStyle(fontSize: 18, color: AppColors.secondaryText, decoration: TextDecoration.lineThrough),
                  ),
                ),
            ],
          ),
          const Divider(height: 32, thickness: 0.8),

          Text('Description', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: AppColors.primaryText)),
          const SizedBox(height: 8),
          Text(_product!.description, style: const TextStyle(fontSize: 15, color: AppColors.secondaryText, height: 1.55)),
          const Divider(height: 32, thickness: 0.8),

          Text('Asset Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: AppColors.primaryText)),
          const SizedBox(height: 12),
          ..._product!.details.included.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(children: [const Icon(FontAwesomeIcons.checkCircle, color: Colors.green, size: 16), const SizedBox(width: 10), Expanded(child: Text(item, style: const TextStyle(fontSize: 14, color: AppColors.primaryText)))]),
          )).toList(),
          _buildDetailRow(FontAwesomeIcons.fileLines, "File Types", _product!.details.fileTypes),
          _buildDetailRow(FontAwesomeIcons.database, "File Size", _product!.details.fileSize),
          _buildDetailRow(FontAwesomeIcons.tools, "Compatible With", _product!.details.compatibility),
          _buildDetailRow(FontAwesomeIcons.history, "Last Updated", _product!.details.lastUpdated),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.iconGrey, size: 14),
          const SizedBox(width: 10),
          Text("$label: ", style: const TextStyle(fontSize: 14, color: AppColors.secondaryText)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.primaryText))),
        ],
      ),
    );
  }
}
