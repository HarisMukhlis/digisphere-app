// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:digisphere_app/models/product_model.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/models/category_model.dart';
import 'package:digisphere_app/widgets/product_card.dart';
import 'package:digisphere_app/widgets/category_item.dart';
import 'package:digisphere_app/screens/featured_product_list_item.dart';
import 'package:digisphere_app/screens/product_detail_screen.dart';
import 'package:digisphere_app/screens/browse_screen.dart';
import 'package:digisphere_app/screens/creator_profile_screen.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:digisphere_app/screens/cart_screen.dart'; // For globalCartItems and CartItem
import 'package:digisphere_app/utils/helpers.dart';
import 'package:digisphere_app/utils/app_text_styles.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:digisphere_app/services/api_service.dart'; // Import ApiService

class HomeScreen extends StatefulWidget {
  final VoidCallback onStartSelling;
  final UserModel? currentUser; // ADDED: To pass to ProductDetailScreen

  const HomeScreen({
    super.key,
    required this.onStartSelling,
    this.currentUser, // ADDED
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  List<ProductModel> _newArrivalProducts = [];
  List<ProductModel> _featuredProducts = [];
  List<UserModel> _topCreators = [];
  // final List<CategoryModel> _categories = dummyCategories;
  List<CategoryModel> _categories = [];

  String _countdownDisplay = "23:59:59";
  Ticker? _ticker;

  bool _isLoadingNewArrivals = true;
  bool _isLoadingFeatured = true;
  bool _isLoadingCategories = true;
  String? _errorNewArrivals;
  String? _errorFeatured;
  String? _errorCategories;

  @override
  void initState() {
    super.initState();
    print("[HomeScreen] initState: Calling _fetchHomeScreenData...");
    _fetchHomeScreenData();
    _startCountdown();
    _topCreators = dummyCreatorsData.values.take(4).toList();
  }

  Future<void> _fetchHomeScreenData() async {
    print("[HomeScreen] _fetchHomeScreenData: Starting to fetch data...");
    await Future.wait([
      _fetchCategories(),
      _fetchNewArrivals(),
      _fetchFeaturedProducts(),
    ]);
    print("[HomeScreen] _fetchHomeScreenData: Finished fetching data.");
  }

  Future<void> _fetchCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _errorCategories = null;
    });
    try {
      final categories = await _apiService.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoadingCategories = false;
        });
      }
    } catch (e) {
      print("Error fetching categories: $e");
      if (mounted) {
        setState(() {
          _errorCategories = "Could not load categories.";
          _isLoadingCategories = false;
        });
      }
    }
  }

  Future<void> _fetchNewArrivals() async {
    print("[HomeScreen] _fetchNewArrivals: Attempting to fetch new arrivals...");
    setState(() {
      _isLoadingNewArrivals = true;
      _errorNewArrivals = null;
    });
    try {
      final products = await _apiService.getProducts(
        sortBy: 'createdAt',
        sortOrder: 'desc',
        limit: 4,
      );
      if (mounted) {
        setState(() {
          _newArrivalProducts = products;
          _isLoadingNewArrivals = false;
        });
      }
    } catch (e) {
      print("Error fetching new arrivals: $e");
      if (mounted) {
        setState(() {
          _errorNewArrivals = "Could not load new arrivals.";
          _isLoadingNewArrivals = false;
        });
      }
    }
  }

  Future<void> _fetchFeaturedProducts() async {
    print("[HomeScreen] _fetchFeaturedProducts: Attempting to fetch featured products...");
    setState(() {
      _isLoadingFeatured = true;
      _errorFeatured = null;
    });
    try {
      final products = await _apiService.getProducts(
        isFeatured: true,
        limit: 4,
      );
      if (mounted) {
        setState(() {
          _featuredProducts = products;
          _isLoadingFeatured = false;
        });
      }
    } catch (e) {
      print("Error fetching featured products: $e");
      if (mounted) {
        setState(() {
          _errorFeatured = "Could not load featured products.";
          _isLoadingFeatured = false;
        });
      }
    }
  }

  void _startCountdown() {
    if (_ticker == null || !_ticker!.isActive) {
      _ticker = createTicker((elapsed) {
        if (!mounted) {
          _ticker?.stop();
          _ticker?.dispose();
          return;
        }
        const totalDurationInSeconds = 24 * 60 * 60;
        final remainingSeconds = totalDurationInSeconds - elapsed.inSeconds;

        if (remainingSeconds <= 0) {
          setState(() => _countdownDisplay = "Expired!");
          _ticker?.stop();
          _ticker?.dispose();
          return;
        }

        final hours = (remainingSeconds ~/ 3600).toString().padLeft(2, '0');
        final minutes = ((remainingSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
        final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');

        if (mounted) setState(() => _countdownDisplay = "$hours:$minutes:$seconds");
      });
      _ticker!.start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  void _navigateToProductDetail(String productId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          productId: productId,
          currentUser: widget.currentUser, // Pass currentUser
        ),
      ),
    );
  }

  void _navigateToBrowse(String filterParam, {String? categoryName}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BrowseScreen(
          filterParam: filterParam,
          currentUser: widget.currentUser, // Pass currentUser
        ),
      ),
    );
  }

  void _navigateToCreatorProfile(String username) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreatorProfileScreen(username: username)),
    );
  }

  void _handleAddToCart(ProductModel product) {
    final existingItemIndex = globalCartItems.indexWhere((item) => item.product.id == product.id);
    if (existingItemIndex != -1) {
      globalCartItems[existingItemIndex].quantity++;
    } else {
      globalCartItems.add(CartItem(product: product, quantity: 1));
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} (${formatIDR(product.price)}) added to cart!'),
        backgroundColor: AppColors.accent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildProductSection({
    required String title,
    String? subtitle,
    required bool isLoading,
    required List<ProductModel> products,
    String? error,
    bool isNewArrivalSection = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.heading2),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption.copyWith(fontSize: 13)),
                ]
              ],
            ),
            if (isNewArrivalSection)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.clock, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(_countdownDisplay, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF4B5563))),
                  ],
                ),
              )
            else
              TextButton(
                onPressed: () => _navigateToBrowse(title.toLowerCase().replaceAll(' ', '_')),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50,30)),
                child: const Text("See all", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.accent)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator(color: AppColors.accent)))
        else if (error != null)
          Center(child: Padding(padding: const EdgeInsets.all(32.0), child: Text(error, style: const TextStyle(color: AppColors.priceRed))))
        else if (products.isEmpty)
            Center(child: Padding(padding: const EdgeInsets.all(32.0), child: Text('No ${title.toLowerCase()} found yet.', style: const TextStyle(color: AppColors.secondaryText))))
          else if (title == "Featured Products")
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return SizedBox(
                      width: MediaQuery.of(context).size.width * 0.85,
                      child: FeaturedProductListItem(
                        product: product,
                        onTap: () => _navigateToProductDetail(product.id),
                      ),
                    );
                  },
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    onTap: () => _navigateToProductDetail(product.id),
                    onAddToCart: () => _handleAddToCart(product),
                  );
                },
              ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _fetchHomeScreenData,
        color: AppColors.accent,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(24.0),
                margin: const EdgeInsets.only(bottom: 24.0),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16.0),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      "Sell & Discover Digital Assets",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Join our community of 10,000+ creators and find unique assets.",
                      style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9), height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: widget.onStartSelling,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.accentLight,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Inter'),
                      ),
                      child: const Text("Start Selling"),
                    ),
                  ],
                ),
              ),
              _buildSectionHeader("Browse Categories", () => _navigateToBrowse('all_categories')),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return CategoryItem(
                    category: category,
                    onTap: () => _navigateToBrowse(category.id, categoryName: category.name),
                  );
                },
              ),
              const SizedBox(height: 32),
              _buildProductSection(
                title: "New Arrivals",
                subtitle: "Limited time offer!",
                isLoading: _isLoadingNewArrivals,
                products: _newArrivalProducts,
                error: _errorNewArrivals,
                isNewArrivalSection: true,
              ),
              const SizedBox(height: 32),
              _buildSectionHeader("Top Creators", () => _navigateToBrowse('all_creators')),
              SizedBox(
                height: 115,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _topCreators.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final creator = _topCreators[index];
                    return InkWell(
                      onTap: () => _navigateToCreatorProfile(creator.username),
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: AppColors.creatorGradient.colors[0],
                            backgroundImage: creator.avatarUrl != null && creator.avatarUrl!.isNotEmpty
                                ? CachedNetworkImageProvider(creator.avatarUrl!)
                                : null,
                            child: creator.avatarUrl == null || creator.avatarUrl!.isEmpty
                                ? Text(
                                creator.name.isNotEmpty ? creator.name.substring(0,1).toUpperCase() : 'C',
                                style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)
                            )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(creator.username, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primaryText)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              _buildProductSection(
                title: "Featured Products",
                isLoading: _isLoadingFeatured,
                products: _featuredProducts,
                error: _errorFeatured,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAllPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Text(title, style: AppTextStyles.heading2),
          TextButton(
            onPressed: onSeeAllPressed,
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50,30)),
            child: const Text(
              "See all",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

