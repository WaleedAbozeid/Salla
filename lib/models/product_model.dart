import 'package:cloud_firestore/cloud_firestore.dart';

enum ProductCategory {
  clothing,
  accessories,
  shoes,
  bags,
  jewelry,
  electronics,
  home,
  beauty,
  sports,
  books,
}

enum ProductSize { xs, s, m, l, xl, xxl, xxxl, oneSize }

enum ProductColor {
  red,
  blue,
  green,
  yellow,
  orange,
  purple,
  pink,
  black,
  white,
  gray,
  brown,
  navy,
  beige,
  gold,
  silver,
}

class ProductModel {
  final String id;
  final String name;
  final String description;
  final String brand;
  final ProductCategory category;
  final List<String> images;
  final double price;
  final double originalPrice;
  final double discountPercentage;
  final List<ProductSize> availableSizes;
  final List<ProductColor> availableColors;
  final Map<String, int> stock;
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final bool isActive;
  final bool isFeatured;
  final bool isOnSale;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String sellerId;
  final Map<String, dynamic> specifications;
  final List<ReviewModel> reviews;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.brand,
    required this.category,
    required this.images,
    required this.price,
    this.originalPrice = 0.0,
    this.discountPercentage = 0.0,
    this.availableSizes = const [],
    this.availableColors = const [],
    this.stock = const {},
    this.rating = 0.0,
    this.reviewCount = 0,
    this.tags = const [],
    this.isActive = true,
    this.isFeatured = false,
    this.isOnSale = false,
    required this.createdAt,
    required this.updatedAt,
    required this.sellerId,
    this.specifications = const {},
    this.reviews = const [],
  });

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      brand: data['brand'] ?? '',
      category: ProductCategory.values[data['category'] ?? 0],
      images: List<String>.from(data['images'] ?? []),
      price: (data['price'] ?? 0.0).toDouble(),
      originalPrice: (data['originalPrice'] ?? 0.0).toDouble(),
      discountPercentage: (data['discountPercentage'] ?? 0.0).toDouble(),
      availableSizes:
          (data['availableSizes'] as List<dynamic>?)
              ?.map((e) => ProductSize.values[e])
              .toList() ??
          [],
      availableColors:
          (data['availableColors'] as List<dynamic>?)
              ?.map((e) => ProductColor.values[e])
              .toList() ??
          [],
      stock: Map<String, int>.from(data['stock'] ?? {}),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
      isActive: data['isActive'] ?? true,
      isFeatured: data['isFeatured'] ?? false,
      isOnSale: data['isOnSale'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      sellerId: data['sellerId'] ?? '',
      specifications: Map<String, dynamic>.from(data['specifications'] ?? {}),
      reviews:
          (data['reviews'] as List<dynamic>?)
              ?.map((e) => ReviewModel.fromMap(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'brand': brand,
      'category': category.index,
      'images': images,
      'price': price,
      'originalPrice': originalPrice,
      'discountPercentage': discountPercentage,
      'availableSizes': availableSizes.map((e) => e.index).toList(),
      'availableColors': availableColors.map((e) => e.index).toList(),
      'stock': stock,
      'rating': rating,
      'reviewCount': reviewCount,
      'tags': tags,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'isOnSale': isOnSale,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'sellerId': sellerId,
      'specifications': specifications,
      'reviews': reviews.map((e) => e.toMap()).toList(),
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    String? brand,
    ProductCategory? category,
    List<String>? images,
    double? price,
    double? originalPrice,
    double? discountPercentage,
    List<ProductSize>? availableSizes,
    List<ProductColor>? availableColors,
    Map<String, int>? stock,
    double? rating,
    int? reviewCount,
    List<String>? tags,
    bool? isActive,
    bool? isFeatured,
    bool? isOnSale,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? sellerId,
    Map<String, dynamic>? specifications,
    List<ReviewModel>? reviews,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      images: images ?? this.images,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      availableSizes: availableSizes ?? this.availableSizes,
      availableColors: availableColors ?? this.availableColors,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      tags: tags ?? this.tags,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      isOnSale: isOnSale ?? this.isOnSale,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sellerId: sellerId ?? this.sellerId,
      specifications: specifications ?? this.specifications,
      reviews: reviews ?? this.reviews,
    );
  }

  bool get hasDiscount => discountPercentage > 0;
  double get discountedPrice => price * (1 - discountPercentage / 100);
  bool get isInStock => stock.values.any((count) => count > 0);
  int get totalStock => stock.values.fold(0, (sum, count) => sum + count);

  @override
  String toString() {
    return 'ProductModel(id: $id, name: $name, brand: $brand, category: $category, price: $price, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductModel && other.id == id;
  }

  @override
  int get hashCode {
    return id.hashCode;
  }
}

class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhoto;
  final double rating;
  final String comment;
  final List<String> images;
  final bool isVerified;
  final DateTime createdAt;
  final Map<String, dynamic> helpful;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhoto,
    required this.rating,
    required this.comment,
    this.images = const [],
    this.isVerified = false,
    required this.createdAt,
    this.helpful = const {},
  });

  factory ReviewModel.fromMap(Map<String, dynamic> data) {
    return ReviewModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhoto: data['userPhoto'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      comment: data['comment'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      isVerified: data['isVerified'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      helpful: Map<String, dynamic>.from(data['helpful'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhoto': userPhoto,
      'rating': rating,
      'comment': comment,
      'images': images,
      'isVerified': isVerified,
      'createdAt': Timestamp.fromDate(createdAt),
      'helpful': helpful,
    };
  }

  ReviewModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userPhoto,
    double? rating,
    String? comment,
    List<String>? images,
    bool? isVerified,
    DateTime? createdAt,
    Map<String, dynamic>? helpful,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhoto: userPhoto ?? this.userPhoto,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      images: images ?? this.images,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      helpful: helpful ?? this.helpful,
    );
  }
}
