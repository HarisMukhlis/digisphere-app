// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:digisphere_app/models/user_model.dart';
import 'package:digisphere_app/models/product_model.dart';
import 'package:digisphere_app/models/category_model.dart'; // <-- ADD THIS IMPORT

class ApiService {
  static const String _baseUrl = "http://192.168.167.247:3000/api";

  // --- Authentication Services (Keep as is) ---
  // ... signUp, signIn, upgradeToCreator, signOut methods ...
  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
    bool agreeToTerms = true,
    bool receivePromos = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'agreeToTerms': agreeToTerms,
          'receivePromos': receivePromos,
        }),
      );
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 201) {
        print('Sign up successful (API): ${responseData['message']}');
        return UserModel.fromMap(responseData['user'], responseData['user']['_id']);
      } else {
        print('Sign up failed (API): ${responseData['message'] ?? response.body}');
        throw Exception('Failed to sign up: ${responseData['message'] ?? response.reasonPhrase}');
      }
    } catch (e) {
      print('Error in signUp API call: $e');
      rethrow;
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        print('Sign in successful (API): ${responseData['message']}');
        return UserModel.fromMap(responseData['user'], responseData['user']['_id']);
      } else {
        print('Sign in failed (API): ${responseData['message'] ?? response.body}');
        throw Exception('Failed to sign in: ${responseData['message'] ?? response.reasonPhrase}');
      }
    } catch (e) {
      print('Error in signIn API call: $e');
      rethrow;
    }
  }

  Future<UserModel?> upgradeToCreator({
    required String email,
    required String password,
    required String creatorUsername,
    String? bio,
    String? avatarUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/upgrade-to-creator'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'creatorUsername': creatorUsername,
          if (bio != null && bio.isNotEmpty) 'bio': bio,
          if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatarUrl': avatarUrl,
        }),
      );
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print('Account upgrade successful (API): ${responseData['message']}');
        return UserModel.fromMap(responseData['user'], responseData['user']['_id']);
      } else {
        print('Account upgrade failed (API): ${responseData['message'] ?? response.body}');
        throw Exception('Failed to upgrade account: ${responseData['message'] ?? response.reasonPhrase}');
      }
    } catch (e) {
      print('Error in upgradeToCreator API call: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    print('Signed out (API simulation)');
  }

  // --- Product Services (Keep as is, except getProducts and getProductDetail logging) ---
  // ... createProduct, updateProduct, deleteProduct, getProducts, getProductDetail methods ...
  Future<ProductModel?> createProduct({
    required String name,
    required String description,
    required double price,
    double? originalPrice,
    required String category,
    List<String>? tags,
    required String creatorId,
    required List<String> imageUrls,
    String? assetFileUrl,
    required Map<String, dynamic> details,
    bool isFeatured = false,
    bool isPublished = true,
  }) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      final body = jsonEncode({
        'name': name,
        'description': description,
        'price': price,
        if (originalPrice != null) 'originalPrice': originalPrice,
        'category': category,
        'tags': tags ?? [],
        'creatorId': creatorId,
        'images': imageUrls,
        if (assetFileUrl != null) 'assetFileUrl': assetFileUrl,
        'details': details,
        'isFeatured': isFeatured,
        'isPublished': isPublished,
      });
      final response = await http.post(
        Uri.parse('$_baseUrl/products'),
        headers: headers,
        body: body,
      );
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 201) {
        print('Product created successfully (API): ${responseData['message']}');
        return ProductModel.fromMap(responseData['data'], responseData['data']['_id']);
      } else {
        print('Product creation failed (API): ${responseData['message'] ?? response.body}');
        throw Exception('Failed to create product: ${responseData['message'] ?? response.reasonPhrase}');
      }
    } catch (e) {
      print('Error in createProduct API call: $e');
      rethrow;
    }
  }

  Future<ProductModel?> updateProduct(String productId, Map<String, dynamic> updates) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      final body = jsonEncode(updates);
      print("ApiService.updateProduct (ID: $productId) sending body: $body");
      final response = await http.put(
        Uri.parse('$_baseUrl/products/$productId'),
        headers: headers,
        body: body,
      );
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        print('Product updated successfully (API): ${responseData['message']}');
        return ProductModel.fromMap(responseData['data'], responseData['data']['_id']);
      } else {
        print('Product update failed (API): ${responseData['message'] ?? response.body}');
        throw Exception('Failed to update product: ${responseData['message'] ?? response.reasonPhrase}');
      }
    } catch (e) {
      print('Error in updateProduct API call: $e');
      rethrow;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      print("ApiService.deleteProduct: Deleting product with ID: $productId");

      final response = await http.delete(
        Uri.parse('$_baseUrl/products/$productId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('Product deleted successfully (API): ${responseData['message']}');
        return true;
      } else if (response.statusCode == 204) {
        print('Product deleted successfully (API): Status 204 No Content');
        return true;
      }
      else {
        final responseData = jsonDecode(response.body);
        print('Product deletion failed (API): ${responseData['message'] ?? response.body}');
        print('Status Code: ${response.statusCode}');
        print('Response Body: ${response.body}');
        throw Exception('Failed to delete product: ${responseData['message'] ?? response.reasonPhrase}');
      }
    } catch (e) {
      print('Error in deleteProduct API call: $e');
      rethrow;
    }
  }

  Future<List<ProductModel>> getProducts({
    String? category,
    String? creatorUsername,
    bool? isFeatured,
    String? searchQuery,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    int page = 1,
    int limit = 10,
  }) async {
    print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
    print("ApiService.getProducts: METHOD CALLED");
    print("ApiService.getProducts: Params: category=$category, creatorUsername=$creatorUsername, isFeatured=$isFeatured, searchQuery=$searchQuery, sortBy=$sortBy, sortOrder=$sortOrder, page=$page, limit=$limit");
    print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
    try {
      Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      };
      if (category != null && category.isNotEmpty && category.toLowerCase() != 'all_assets' && category.toLowerCase() != 'all_categories') {
        queryParams['category'] = category;
      }
      if (creatorUsername != null && creatorUsername.isNotEmpty) {
        queryParams['creatorUsername'] = creatorUsername;
      }
      if (isFeatured != null) {
        queryParams['isFeatured'] = isFeatured.toString();
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }

      final uri = Uri.parse('$_baseUrl/products').replace(queryParameters: queryParams);
      print("ApiService.getProducts: Fetching from $uri");

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> productData = responseData['data'] ?? [];
        print("ApiService.getProducts: Raw productData from backend: ${productData.length} items.");

        List<ProductModel> mappedProducts = [];
        for (var item in productData) {
          try {
            String docId = item['_id'] ?? item['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
            mappedProducts.add(ProductModel.fromMap(item, docId));
          } catch (e) {
            print("ApiService.getProducts: Error mapping item: $item. Error: $e");
          }
        }
        print("ApiService.getProducts: Mapped ${mappedProducts.length} products successfully.");
        return mappedProducts;
      } else {
        print("ApiService.getProducts: Failed to load products. Status: ${response.statusCode}, Body: ${response.body}");
        throw Exception('Failed to load products (API): Status ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching products (API): $e');
      return [];
    }
  }

  Future<ProductModel?> getProductDetail(String productId) async {
    print("ApiService.getProductDetail: Fetching product with ID: $productId");
    final url = '$_baseUrl/products/$productId';
    print("ApiService.getProductDetail: Requesting URL: $url");
    try {
      final response = await http.get(Uri.parse(url));
      print("ApiService.getProductDetail: Response Status Code: ${response.statusCode}");

      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        print("ApiService.getProductDetail: Product data received: ${responseData['data']}");
        return ProductModel.fromMap(responseData['data'], responseData['data']['_id'] ?? responseData['data']['id'].toString());
      } else if (response.statusCode == 404) {
        print("ApiService.getProductDetail: Product $productId not found (404). Response: ${response.body}");
        return null;
      } else {
        print("ApiService.getProductDetail: Failed to load product $productId. Status: ${response.statusCode}, Body: ${response.body}");
        throw Exception('Failed to load product detail (API): Status ${response.statusCode}');
      }
    } catch (e) {
      print('ApiService.getProductDetail: Error fetching product detail $productId (API): $e');
      if (e is FormatException) {
        print('ApiService.getProductDetail: Received non-JSON response. This often means a server error or wrong endpoint.');
      }
      return null;
    }
  }

  Future<UserModel?> getCreatorProfile(String username) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/creators/$username'));
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return UserModel.fromMap(responseData['data'], responseData['data']['_id'] ?? responseData['data']['id'].toString());
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching creator profile $username (API): $e');
      return null;
    }
  }


  // --- Category Service ---
  Future<List<CategoryModel>> getCategories() async {
    print("ApiService.getCategories: METHOD CALLED");
    try {
      final uri = Uri.parse('$_baseUrl/categories');
      print("ApiService.getCategories: Fetching from $uri");
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> categoryApiData = responseData['data'] ?? [];
        print("ApiService.getCategories: Raw categoryData from backend: ${categoryApiData.length} items.");

        List<CategoryModel> categories = categoryApiData
            .map((item) => CategoryModel.fromApi(item as Map<String, dynamic>))
            .toList();
        print("ApiService.getCategories: Mapped ${categories.length} categories successfully.");
        return categories;
      } else {
        print("ApiService.getCategories: Failed to load categories. Status: ${response.statusCode}, Body: ${response.body}");
        throw Exception('Failed to load categories (API): Status ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching categories (API): $e');
      return []; // Return empty list on error
    }
  }
}
    