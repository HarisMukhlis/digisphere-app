// lib/models/product_model.dart

class ProductDetails {
  final List<String> included;
  final String fileTypes;
  final String fileSize;
  final String compatibility;
  final String lastUpdated;

  ProductDetails({
    required this.included,
    required this.fileTypes,
    required this.fileSize,
    required this.compatibility,
    required this.lastUpdated,
  });

  factory ProductDetails.fromMap(Map<String, dynamic> map) {
    return ProductDetails(
      included: List<String>.from(map['included'] ?? []),
      fileTypes: map['fileTypes'] ?? 'N/A',
      fileSize: map['fileSize'] ?? 'N/A',
      compatibility: map['compatibility'] ?? 'N/A',
      lastUpdated: map['lastUpdated'] ?? (map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt'].toString())?.toIso8601String().substring(0,10) ?? 'N/A' : 'N/A'),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'included': included,
      'fileTypes': fileTypes,
      'fileSize': fileSize,
      'compatibility': compatibility,
      'lastUpdated': lastUpdated,
    };
  }
}

class ProductModel {
  final String id;
  final String name;
  final double price;
  final double? originalPrice;
  final String creatorId;
  final String creatorUsername;
  final double rating;
  final int sales;
  final String category;
  final String description;
  final List<String> images;
  final ProductDetails details;
  final bool isFeatured;
  final bool isNewArrival;
  final List<String> tags;
  final bool isPublished;
  final String? assetFileUrl;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    required this.creatorId,
    required this.creatorUsername,
    required this.rating,
    required this.sales,
    required this.category,
    required this.description,
    required this.images,
    required this.details,
    this.isFeatured = false,
    this.isNewArrival = false,
    required this.tags,
    required this.isPublished,
    this.assetFileUrl,
  });

  factory ProductModel.fromMap(Map<String, dynamic> data, String documentId) {
    String parsedCreatorId = '';
    if (data['creatorId'] is String) {
      parsedCreatorId = data['creatorId'];
    } else if (data['creatorId'] is Map) {
      // If creatorId is populated, it's an object; extract the _id.
      parsedCreatorId = (data['creatorId'] as Map<String, dynamic>)['_id']?.toString() ?? '';
    }

    // Creator username might also be inside the populated creatorId object
    String parsedCreatorUsername = data['creatorUsername'] ?? '';
    if (parsedCreatorUsername.isEmpty && data['creatorId'] is Map) {
      parsedCreatorUsername = (data['creatorId'] as Map<String, dynamic>)['username']?.toString() ?? '@unknown';
    }
    if (parsedCreatorUsername.isEmpty) { // Fallback if still empty
      parsedCreatorUsername = '@unknown';
    }


    return ProductModel(
      id: documentId,
      name: data['name'] ?? 'No Name',
      price: (data['price'] ?? 0.0).toDouble(),
      originalPrice: data['originalPrice']?.toDouble(),
      creatorId: parsedCreatorId, // Use the parsed ID
      creatorUsername: parsedCreatorUsername, // Use parsed or original username
      rating: (data['rating'] ?? 0.0).toDouble(),
      sales: data['sales'] ?? 0,
      category: data['category'] ?? 'Uncategorized',
      description: data['description'] ?? 'No description available.',
      images: List<String>.from(data['images'] ?? []),
      details: ProductDetails.fromMap(data['details'] ?? {'updatedAt': data['updatedAt']}),
      isFeatured: data['isFeatured'] ?? false,
      isNewArrival: data['isNewArrival'] ?? false,
      tags: List<String>.from(data['tags'] ?? []),
      isPublished: data['isPublished'] ?? true,
      assetFileUrl: data['assetFileUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'originalPrice': originalPrice,
      'creatorId': creatorId,
      'creatorUsername': creatorUsername,
      'rating': rating,
      'sales': sales,
      'category': category,
      'description': description,
      'images': images,
      'details': details.toMap(),
      'isFeatured': isFeatured,
      'isNewArrival': isNewArrival,
      'tags': tags,
      'isPublished': isPublished,
      'assetFileUrl': assetFileUrl,
    };
  }
}

// Dummy data update for consistency (example)
final Map<String, ProductModel> dummyProductsData = {
  "prod1": ProductModel(
      id: "prod1",
      name: "Minimal UI Kit",
      price: 225000,
      originalPrice: 450000,
      creatorId: "dummy_creator_1_id",
      creatorUsername: "@designpro",
      rating: 4.8,
      sales: 250,
      category: "Graphics",
      description: "A complete set of minimalist UI components...",
      images: ["https://placehold.co/600x400/E0E7FF/4F46E5?text=Minimal+UI+Kit+1"],
      details: ProductDetails(included: ["100+ UI components"], fileTypes: "Figma, Sketch", fileSize: "24.5 MB", compatibility: "Figma", lastUpdated: "May 20, 2024"),
      isNewArrival: true,
      tags: ["ui", "kit"],
      isPublished: true,
      assetFileUrl: "example.zip"
  ),
};
