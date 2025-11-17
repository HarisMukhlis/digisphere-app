// lib/screens/browse_screen.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/models/product_model.dart';
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/services/api_service.dart';
import 'package:digisphere_app/widgets/product_card.dart';
import 'package:digisphere_app/screens/product_detail_screen.dart';
import 'package:digisphere_app/screens/creator_profile_screen.dart';
import 'package:digisphere_app/utils/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class BrowseScreen extends StatefulWidget {
  final String? filterParam;
  final UserModel? currentUser; // ADDED: To pass to ProductDetailScreen

  const BrowseScreen({
    super.key,
    this.filterParam = "all_assets",
    this.currentUser, // ADDED
  });

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final ApiService _apiService = ApiService();
  List<ProductModel> _displayedProducts = [];
  List<UserModel> _displayedCreators = [];
  String _screenTitle = "Browse Assets";
  String _currentFilterText = "All Assets";
  bool _isLoading = true;
  String? _error;
  bool _isCreatorView = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _applyFilterAndLoadData();
    _searchController.addListener(() {
      _applyFilterAndLoadData(searchQuery: _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilterAndLoadData({String? searchQuery}) {
    String? categoryFilter;
    String? creatorUsernameFilter;
    bool? isFeaturedFilter;
    String sortByFilter = 'createdAt';
    String sortOrderFilter = 'desc';
    _isCreatorView = false;

    if (widget.filterParam == 'all_categories') {
      _screenTitle = "All Categories";
      _currentFilterText = "Showing All Categories";
    } else if (widget.filterParam == 'graphics' || widget.filterParam == 'music' || widget.filterParam == 'videos' || widget.filterParam == 'templates') {
      final categoryProper = widget.filterParam!.replaceFirst(widget.filterParam![0], widget.filterParam![0].toUpperCase());
      categoryFilter = widget.filterParam!.toLowerCase();
      _screenTitle = "Category: $categoryProper";
      _currentFilterText = "Assets in $categoryProper";
    } else if (widget.filterParam == 'all_creators') {
      _screenTitle = "All Creators";
      _currentFilterText = "Showing All Creators";
      _isCreatorView = true;
      _displayedCreators = dummyCreatorsData.values.toList();
      setState(() => _isLoading = false);
      return;
    } else if (widget.filterParam == 'featured_products') {
      isFeaturedFilter = true;
      _screenTitle = "Featured Products";
      _currentFilterText = "Showing Featured Products";
    } else if (widget.filterParam != null && widget.filterParam!.startsWith('creator_')) {
      creatorUsernameFilter = widget.filterParam!.substring('creator_'.length);
      _screenTitle = "Assets by $creatorUsernameFilter";
      _currentFilterText = "Assets by $creatorUsernameFilter";
    } else {
      _screenTitle = "Browse All Assets";
      _currentFilterText = "All Assets";
    }

    _fetchProducts(
      category: categoryFilter,
      creatorUsername: creatorUsernameFilter,
      isFeatured: isFeaturedFilter,
      searchQuery: searchQuery,
      sortBy: sortByFilter,
      sortOrder: sortOrderFilter,
    );
  }

  Future<void> _fetchProducts({
    String? category,
    String? creatorUsername,
    bool? isFeatured,
    String? searchQuery,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final products = await _apiService.getProducts(
        category: category,
        creatorUsername: creatorUsername,
        isFeatured: isFeatured,
        searchQuery: searchQuery,
        sortBy: sortBy,
        sortOrder: sortOrder,
        limit: 20,
      );

      if (mounted) {
        setState(() {
          _displayedProducts = products;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching products for browse: $e");
      if (mounted) {
        setState(() {
          _error = "Could not load products. Please try again.";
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filters',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Filter options (Not implemented yet)')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _applyFilterAndLoadData(searchQuery: _searchController.text),
        color: AppColors.accent,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: _isCreatorView ? 'Search creators...' : 'Search assets, categories...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.iconGrey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                ),
                onSubmitted: (value) => _applyFilterAndLoadData(searchQuery: value),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _isLoading ? "Loading..." : (_isCreatorView ? "${_displayedCreators.length} creators found" : "${_displayedProducts.length} assets found for \"${_currentFilterText}\""),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                  : _error != null
                  ? Center(child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(_error!, style: const TextStyle(color: AppColors.priceRed, fontSize: 16), textAlign: TextAlign.center),
              ))
                  : _isCreatorView
                  ? _buildCreatorsGrid()
                  : _buildProductsGrid(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsGrid() {
    if (_displayedProducts.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(30.0),
        child: Text('No assets found matching your criteria.', style: TextStyle(color: AppColors.secondaryText, fontSize: 16)),
      ));
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: _displayedProducts.length,
      itemBuilder: (context, index) {
        final product = _displayedProducts[index];
        return ProductCard(
          product: product,
          onTap: () => _navigateToProductDetail(product.id),
        );
      },
    );
  }

  Widget _buildCreatorsGrid() {
    if (_displayedCreators.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(30.0),
        child: Text('No creators found.', style: TextStyle(color: AppColors.secondaryText, fontSize: 16)),
      ));
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.9,
      ),
      itemCount: _displayedCreators.length,
      itemBuilder: (context, index) {
        final creator = _displayedCreators[index];
        return InkWell(
          onTap: () => _navigateToCreatorProfile(creator.username),
          borderRadius: BorderRadius.circular(12),
          child: Card(
            elevation: 1.0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    color: Colors.grey.shade200,
                    child: creator.avatarUrl != null && creator.avatarUrl!.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: creator.avatarUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context,url) => const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent,)),
                      errorWidget: (context, url, error) => Center(child: Icon(FontAwesomeIcons.userAstronaut, size: 30, color: Colors.grey.shade400,)),
                    )
                        : Center(child: Icon(FontAwesomeIcons.userAstronaut, size: 30, color: Colors.grey.shade400,)),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(creator.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,),
                        Text(creator.username, style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),  maxLines: 1, overflow: TextOverflow.ellipsis,),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
