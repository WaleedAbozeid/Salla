import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:salla/models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all products with pagination
  Future<List<ProductModel>> getProducts({
    int limit = 20,
    DocumentSnapshot? startAfter,
    ProductCategory? category,
    String? searchQuery,
    double? minPrice,
    double? maxPrice,
    bool? isOnSale,
    bool? isFeatured,
  }) async {
    try {
      Query query = _firestore
          .collection('products')
          .where('isActive', isEqualTo: true);

      // Apply filters
      if (category != null) {
        query = query.where('category', isEqualTo: category.index);
      }

      if (isOnSale == true) {
        query = query.where('isOnSale', isEqualTo: true);
      }

      if (isFeatured == true) {
        query = query.where('isFeatured', isEqualTo: true);
      }

      if (minPrice != null) {
        query = query.where('price', isGreaterThanOrEqualTo: minPrice);
      }

      if (maxPrice != null) {
        query = query.where('price', isLessThanOrEqualTo: maxPrice);
      }

      // Apply search
      if (searchQuery != null && searchQuery.isNotEmpty) {
        // Note: Firestore doesn't support full-text search natively
        // This would require Algolia or similar search service
        // For now, we'll filter by name containing the search query
        query = query
            .where('name', isGreaterThanOrEqualTo: searchQuery)
            .where('name', isLessThanOrEqualTo: searchQuery + '\uf8ff');
      }

      // Apply pagination
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(limit);

      QuerySnapshot snapshot = await query.get();
      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  // Get featured products
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('isFeatured', isEqualTo: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch featured products: $e');
    }
  }

  // Get products on sale
  Future<List<ProductModel>> getSaleProducts({int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('isOnSale', isEqualTo: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch sale products: $e');
    }
  }

  // Get products by category
  Future<List<ProductModel>> getProductsByCategory(
    ProductCategory category, {
    int limit = 20,
  }) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('category', isEqualTo: category.index)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products by category: $e');
    }
  }

  // Get product by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('products')
          .doc(productId)
          .get();
      if (doc.exists) {
        return ProductModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch product: $e');
    }
  }

  // Search products
  Future<List<ProductModel>> searchProducts(
    String query, {
    int limit = 20,
  }) async {
    try {
      // Since Firestore doesn't support full-text search,
      // we'll search by name and brand
      Query nameQuery = _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: query + '\uf8ff')
          .limit(limit);

      Query brandQuery = _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('brand', isGreaterThanOrEqualTo: query)
          .where('brand', isLessThanOrEqualTo: query + '\uf8ff')
          .limit(limit);

      QuerySnapshot nameSnapshot = await nameQuery.get();
      QuerySnapshot brandSnapshot = await brandQuery.get();

      List<ProductModel> products = [];
      Set<String> productIds = {};

      // Add products from name search
      for (var doc in nameSnapshot.docs) {
        String productId = doc.id;
        if (!productIds.contains(productId)) {
          products.add(ProductModel.fromFirestore(doc));
          productIds.add(productId);
        }
      }

      // Add products from brand search (avoiding duplicates)
      for (var doc in brandSnapshot.docs) {
        String productId = doc.id;
        if (!productIds.contains(productId)) {
          products.add(ProductModel.fromFirestore(doc));
          productIds.add(productId);
        }
      }

      return products.take(limit).toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }

  // Get related products
  Future<List<ProductModel>> getRelatedProducts(
    String productId, {
    int limit = 10,
  }) async {
    try {
      ProductModel? product = await getProductById(productId);
      if (product == null) return [];

      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('category', isEqualTo: product.category.index)
          .where(FieldPath.documentId, isNotEqualTo: productId)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch related products: $e');
    }
  }

  // Get products by brand
  Future<List<ProductModel>> getProductsByBrand(
    String brand, {
    int limit = 20,
  }) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('brand', isEqualTo: brand)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products by brand: $e');
    }
  }

  // Get product reviews
  Future<List<ReviewModel>> getProductReviews(
    String productId, {
    int limit = 20,
  }) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('products')
          .doc(productId)
          .get();
      if (!doc.exists) return [];

      ProductModel product = ProductModel.fromFirestore(doc);
      return product.reviews.take(limit).toList();
    } catch (e) {
      throw Exception('Failed to fetch product reviews: $e');
    }
  }

  // Add product review
  Future<void> addProductReview(String productId, ReviewModel review) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'reviews': FieldValue.arrayUnion([review.toMap()]),
        'reviewCount': FieldValue.increment(1),
      });

      // Update average rating
      DocumentSnapshot doc = await _firestore
          .collection('products')
          .doc(productId)
          .get();
      if (doc.exists) {
        ProductModel product = ProductModel.fromFirestore(doc);
        double newRating =
            ((product.rating * product.reviewCount) + review.rating) /
            (product.reviewCount + 1);

        await _firestore.collection('products').doc(productId).update({
          'rating': newRating,
        });
      }
    } catch (e) {
      throw Exception('Failed to add product review: $e');
    }
  }

  // Update product stock
  Future<void> updateProductStock(
    String productId,
    Map<String, int> stock,
  ) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'stock': stock,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update product stock: $e');
    }
  }

  // Get product categories
  Future<List<ProductCategory>> getCategories() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .get();

      Set<ProductCategory> categories = {};
      for (var doc in snapshot.docs) {
        ProductModel product = ProductModel.fromFirestore(doc);
        categories.add(product.category);
      }

      return categories.toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  // Get popular products (by rating and review count)
  Future<List<ProductModel>> getPopularProducts({int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .orderBy('rating', descending: true)
          .orderBy('reviewCount', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch popular products: $e');
    }
  }

  // Get new arrivals (by creation date)
  Future<List<ProductModel>> getNewArrivals({int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch new arrivals: $e');
    }
  }
}
