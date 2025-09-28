import 'package:flutter/foundation.dart';
import 'package:salla/models/product_model.dart';
import 'package:salla/services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _saleProducts = [];
  List<ProductModel> _popularProducts = [];
  List<ProductModel> _newArrivals = [];
  List<ProductCategory> _categories = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  bool _isLoadingFeatured = false;
  bool _isLoadingSale = false;
  bool _isLoadingPopular = false;
  bool _isLoadingNewArrivals = false;
  bool _isLoadingCategories = false;
  String? _error;

  // Getters
  List<ProductModel> get products => _products;
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get saleProducts => _saleProducts;
  List<ProductModel> get popularProducts => _popularProducts;
  List<ProductModel> get newArrivals => _newArrivals;
  List<ProductCategory> get categories => _categories;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  bool get isLoadingFeatured => _isLoadingFeatured;
  bool get isLoadingSale => _isLoadingSale;
  bool get isLoadingPopular => _isLoadingPopular;
  bool get isLoadingNewArrivals => _isLoadingNewArrivals;
  bool get isLoadingCategories => _isLoadingCategories;
  String? get error => _error;

  // Get products with filters
  Future<void> getProducts({
    int limit = 20,
    ProductCategory? category,
    String? searchQuery,
    double? minPrice,
    double? maxPrice,
    bool? isOnSale,
    bool? isFeatured,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, create sample products instead of calling Firebase
      _products = _getSampleProducts();

      // Apply filters
      if (category != null) {
        _products = _products.where((p) => p.category == category).toList();
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        _products = _products
            .where(
              (p) =>
                  p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                  p.description.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ),
            )
            .toList();
      }

      if (minPrice != null) {
        _products = _products.where((p) => p.price >= minPrice).toList();
      }

      if (maxPrice != null) {
        _products = _products.where((p) => p.price <= maxPrice).toList();
      }

      if (isOnSale == true) {
        _products = _products.where((p) => p.isOnSale).toList();
      }

      if (isFeatured == true) {
        _products = _products.where((p) => p.isFeatured).toList();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get featured products
  Future<void> getFeaturedProducts({int limit = 10}) async {
    _isLoadingFeatured = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, use sample products
      _featuredProducts = _getSampleProducts()
          .where((p) => p.isFeatured)
          .take(limit)
          .toList();
      _isLoadingFeatured = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingFeatured = false;
      notifyListeners();
    }
  }

  // Get sale products
  Future<void> getSaleProducts({int limit = 10}) async {
    _isLoadingSale = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, use sample products
      _saleProducts = _getSampleProducts()
          .where((p) => p.isOnSale)
          .take(limit)
          .toList();
      _isLoadingSale = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingSale = false;
      notifyListeners();
    }
  }

  // Get popular products
  Future<void> getPopularProducts({int limit = 10}) async {
    _isLoadingPopular = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, use sample products sorted by rating
      _popularProducts =
          _getSampleProducts().where((p) => p.rating >= 4.0).toList()
            ..sort((a, b) => b.rating.compareTo(a.rating));
      _popularProducts = _popularProducts.take(limit).toList();
      _isLoadingPopular = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingPopular = false;
      notifyListeners();
    }
  }

  // Get new arrivals
  Future<void> getNewArrivals({int limit = 10}) async {
    _isLoadingNewArrivals = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, use sample products sorted by creation date
      _newArrivals = _getSampleProducts().toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _newArrivals = _newArrivals.take(limit).toList();
      _isLoadingNewArrivals = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingNewArrivals = false;
      notifyListeners();
    }
  }

  // Get product by ID
  Future<void> getProductById(String productId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, find product from sample data
      _selectedProduct = _getSampleProducts().firstWhere(
        (product) => product.id == productId,
        orElse: () => throw Exception('Product not found'),
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search products
  Future<void> searchProducts(String query, {int limit = 20}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.searchProducts(query, limit: limit);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get related products
  Future<void> getRelatedProducts(String productId, {int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      List<ProductModel> relatedProducts = await _productService
          .getRelatedProducts(productId, limit: limit);
      // Add to existing products or replace
      _products = relatedProducts;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get products by category
  Future<void> getProductsByCategory(
    ProductCategory category, {
    int limit = 20,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.getProductsByCategory(
        category,
        limit: limit,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get products by brand
  Future<void> getProductsByBrand(String brand, {int limit = 20}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.getProductsByBrand(brand, limit: limit);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get product reviews
  Future<List<ReviewModel>> getProductReviews(
    String productId, {
    int limit = 20,
  }) async {
    try {
      return await _productService.getProductReviews(productId, limit: limit);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  // Add product review
  Future<bool> addProductReview(String productId, ReviewModel review) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _productService.addProductReview(productId, review);
      // Refresh product data after adding review
      if (_selectedProduct?.id == productId) {
        await getProductById(productId);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get categories
  Future<void> getCategories() async {
    _isLoadingCategories = true;
    _error = null;
    notifyListeners();

    try {
      // For demo purposes, create sample categories
      _categories = [
        ProductCategory.clothing,
        ProductCategory.accessories,
        ProductCategory.shoes,
        ProductCategory.bags,
        ProductCategory.jewelry,
        ProductCategory.electronics,
        ProductCategory.home,
        ProductCategory.beauty,
        ProductCategory.sports,
        ProductCategory.books,
      ];
      _isLoadingCategories = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  // Clear selected product
  void clearSelectedProduct() {
    _selectedProduct = null;
    notifyListeners();
  }

  // Clear all products
  void clearProducts() {
    _products = [];
    _featuredProducts = [];
    _saleProducts = [];
    _popularProducts = [];
    _newArrivals = [];
    _categories = [];
    _selectedProduct = null;
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh all data
  Future<void> refreshAllData() async {
    await Future.wait([
      getFeaturedProducts(),
      getSaleProducts(),
      getPopularProducts(),
      getNewArrivals(),
      getCategories(),
    ]);
  }

  // Get products by price range
  Future<void> getProductsByPriceRange(
    double minPrice,
    double maxPrice, {
    int limit = 20,
  }) async {
    await getProducts(limit: limit, minPrice: minPrice, maxPrice: maxPrice);
  }

  // Get products on sale
  Future<void> getProductsOnSale({int limit = 20}) async {
    await getProducts(limit: limit, isOnSale: true);
  }

  // Get featured products only
  Future<void> getFeaturedProductsOnly({int limit = 20}) async {
    await getProducts(limit: limit, isFeatured: true);
  }

  // Set selected product
  void setSelectedProduct(ProductModel product) {
    _selectedProduct = product;
    notifyListeners();
  }

  // Update product stock
  Future<void> updateProductStock(
    String productId,
    Map<String, int> stock,
  ) async {
    try {
      await _productService.updateProductStock(productId, stock);
      // Refresh product if it's the selected one
      if (_selectedProduct?.id == productId) {
        await getProductById(productId);
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Get sample products for demo
  List<ProductModel> _getSampleProducts() {
    return [
      ProductModel(
        id: '1',
        name: 'Classic White T-Shirt',
        description:
            'A comfortable and stylish white t-shirt made from 100% cotton.',
        brand: 'FashionCo',
        category: ProductCategory.clothing,
        images: [
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=500',
          'https://images.unsplash.com/photo-1503341504253-dff4815485f1?w=500',
        ],
        price: 29.99,
        originalPrice: 39.99,
        discountPercentage: 25.0,
        availableSizes: [
          ProductSize.xs,
          ProductSize.s,
          ProductSize.m,
          ProductSize.l,
          ProductSize.xl,
        ],
        availableColors: [ProductColor.black, ProductColor.white],
        stock: {
          'xs_black': 10,
          's_black': 15,
          'm_black': 20,
          'l_black': 15,
          'xl_black': 10,
        },
        rating: 4.5,
        reviewCount: 128,
        tags: ['cotton', 'casual', 'basic'],
        isActive: true,
        isFeatured: true,
        isOnSale: true,
        sellerId: 'seller1',
        specifications: {
          'Material': '100% Cotton',
          'Care Instructions': 'Machine wash cold',
          'Fit': 'Regular',
          'Origin': 'Made in USA',
        },
        reviews: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: '2',
        name: 'Premium Leather Jacket',
        description: 'Handcrafted leather jacket with premium quality leather.',
        brand: 'LeatherCraft',
        category: ProductCategory.clothing,
        images: [
          'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500',
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500',
        ],
        price: 299.99,
        originalPrice: 399.99,
        discountPercentage: 25.0,
        availableSizes: [
          ProductSize.s,
          ProductSize.m,
          ProductSize.l,
          ProductSize.xl,
          ProductSize.xxl,
        ],
        availableColors: [ProductColor.black, ProductColor.brown],
        stock: {
          's_black': 5,
          'm_black': 8,
          'l_black': 6,
          'xl_black': 4,
          'xxl_black': 2,
        },
        rating: 4.8,
        reviewCount: 89,
        tags: ['leather', 'premium', 'jacket'],
        isActive: true,
        isFeatured: true,
        isOnSale: true,
        sellerId: 'seller2',
        specifications: {
          'Material': '100% Genuine Leather',
          'Care Instructions': 'Professional leather cleaning only',
          'Fit': 'Slim',
          'Origin': 'Handcrafted in Italy',
        },
        reviews: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: '3',
        name: 'Wireless Bluetooth Headphones',
        description:
            'High-quality wireless headphones with noise cancellation.',
        brand: 'TechSound',
        category: ProductCategory.electronics,
        images: [
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
          'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=500',
        ],
        price: 199.99,
        originalPrice: 249.99,
        discountPercentage: 20.0,
        availableSizes: [ProductSize.oneSize],
        availableColors: [
          ProductColor.black,
          ProductColor.white,
          ProductColor.gray,
        ],
        stock: {'oneSize_black': 25, 'oneSize_white': 20, 'oneSize_gray': 15},
        rating: 4.6,
        reviewCount: 256,
        tags: ['wireless', 'bluetooth', 'noise-cancellation'],
        isActive: true,
        isFeatured: true,
        isOnSale: true,
        sellerId: 'seller3',
        specifications: {
          'Battery Life': '30 hours',
          'Connectivity': 'Bluetooth 5.0',
          'Noise Cancellation': 'Active',
          'Water Resistance': 'IPX4',
        },
        reviews: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: '4',
        name: 'Running Shoes',
        description:
            'Comfortable running shoes with advanced cushioning technology.',
        brand: 'SportMax',
        category: ProductCategory.shoes,
        images: [
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500',
          'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=500',
        ],
        price: 129.99,
        originalPrice: 159.99,
        discountPercentage: 18.75,
        availableSizes: [
          ProductSize.s,
          ProductSize.m,
          ProductSize.l,
          ProductSize.xl,
          ProductSize.xxl,
          ProductSize.xxxl,
        ],
        availableColors: [
          ProductColor.black,
          ProductColor.white,
          ProductColor.red,
        ],
        stock: {
          's_black': 12,
          'm_black': 15,
          'l_black': 18,
          'xl_black': 12,
          'xxl_black': 8,
          'xxxl_black': 5,
        },
        rating: 4.4,
        reviewCount: 189,
        tags: ['running', 'sports', 'comfortable'],
        isActive: true,
        isFeatured: false,
        isOnSale: true,
        sellerId: 'seller5',
        specifications: {
          'Material': 'Mesh Upper with Rubber Sole',
          'Weight': '280g',
          'Cushioning': 'Advanced Air Technology',
          'Origin': 'Made in Vietnam',
        },
        reviews: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: '5',
        name: 'Smart Watch',
        description: 'Feature-rich smartwatch with health monitoring and GPS.',
        brand: 'TechWear',
        category: ProductCategory.electronics,
        images: [
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500',
          'https://images.unsplash.com/photo-1434493789847-2f02dc6ca35d?w=500',
        ],
        price: 399.99,
        originalPrice: 499.99,
        discountPercentage: 20.0,
        availableSizes: [ProductSize.oneSize],
        availableColors: [
          ProductColor.black,
          ProductColor.white,
          ProductColor.gray,
        ],
        stock: {'oneSize_black': 20, 'oneSize_white': 15, 'oneSize_gray': 12},
        rating: 4.5,
        reviewCount: 312,
        tags: ['smartwatch', 'fitness', 'gps'],
        isActive: true,
        isFeatured: true,
        isOnSale: true,
        sellerId: 'seller6',
        specifications: {
          'Display': '1.4" AMOLED',
          'Battery Life': '7 days',
          'Water Resistance': '5ATM',
          'Connectivity': 'Bluetooth, WiFi, GPS',
        },
        reviews: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
