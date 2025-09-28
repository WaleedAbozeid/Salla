import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/models/product_model.dart';
import 'package:salla/providers/product_provider.dart';
import 'package:salla/screens/product/product_detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  
  ProductCategory? _selectedCategory;
  String _sortBy = 'name';
  bool _showOnlySale = false;
  bool _showOnlyFeatured = false;
  double _minPrice = 0;
  double _maxPrice = 1000;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      _loadMoreProducts();
    }
  }

  Future<void> _loadProducts() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    await productProvider.getProducts(
      category: _selectedCategory,
      searchQuery: _searchController.text.isNotEmpty ? _searchController.text : null,
      minPrice: _minPrice > 0 ? _minPrice : null,
      maxPrice: _maxPrice < 1000 ? _maxPrice : null,
      isOnSale: _showOnlySale ? true : null,
      isFeatured: _showOnlyFeatured ? true : null,
    );
  }

  Future<void> _loadMoreProducts() async {
    // Implement pagination if needed
    // For now, we'll just reload the current products
    await _loadProducts();
  }

  void _applyFilters() {
    _loadProducts();
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _sortBy = 'name';
      _showOnlySale = false;
      _showOnlyFeatured = false;
      _minPrice = 0;
      _maxPrice = 1000;
    });
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterBottomSheet();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            color: AppColors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadProducts();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                  borderSide: BorderSide(color: AppColors.lightGray),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                  borderSide: BorderSide(color: AppColors.lightGray),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                  borderSide: BorderSide(color: AppColors.primary),
                ),
              ),
              onSubmitted: (value) {
                _loadProducts();
              },
            ),
          ),

          // Categories filter
          Consumer<ProductProvider>(
            builder: (context, productProvider, child) {
              if (productProvider.categories.isEmpty) {
                return const SizedBox.shrink();
              }

              return Container(
                height: 50,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: productProvider.categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: EdgeInsets.only(right: AppSpacing.sm),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _selectedCategory == null,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = null;
                            });
                            _loadProducts();
                          },
                        ),
                      );
                    }

                    final category = productProvider.categories[index - 1];
                    return Padding(
                      padding: EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(_getCategoryName(category)),
                        selected: _selectedCategory == category,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? category : null;
                          });
                          _loadProducts();
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),

          // Products grid
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, productProvider, child) {
                if (productProvider.isLoading && productProvider.products.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (productProvider.products.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: _loadProducts,
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.all(AppSpacing.md),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                    ),
                    itemCount: productProvider.products.length,
                    itemBuilder: (context, index) {
                      final product = productProvider.products[index];
                      return _buildProductCard(product);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(productId: product.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
          boxShadow: AppShadows.small,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppBorderRadius.lg),
                      topRight: Radius.circular(AppBorderRadius.lg),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: product.images.isNotEmpty ? product.images.first : '',
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColors.lightGray,
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.lightGray,
                        child: const Icon(
                          Icons.image_not_supported,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  
                  // Sale badge
                  if (product.isOnSale)
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                        ),
                        child: Text(
                          '-${product.discountPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: AppTypography.fontSizeXS,
                            fontWeight: AppTypography.medium,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),

                  // Favorite button
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: IconButton(
                      onPressed: () {
                        // Add to favorites
                      },
                      icon: const Icon(
                        Icons.favorite_border,
                        color: AppColors.white,
                        size: 20,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withOpacity(0.3),
                        padding: EdgeInsets.all(AppSpacing.xs),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Product details
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name
                    Text(
                      product.name,
                      style: TextStyle(
                        fontSize: AppTypography.fontSizeSM,
                        fontWeight: AppTypography.medium,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: AppSpacing.xs),

                    // Brand
                    Text(
                      product.brand,
                      style: TextStyle(
                        fontSize: AppTypography.fontSizeXS,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const Spacer(),

                    // Rating
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: product.rating,
                          itemBuilder: (context, index) => const Icon(
                            Icons.star,
                            color: AppColors.warning,
                          ),
                          itemCount: 5,
                          itemSize: 12,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '(${product.reviewCount})',
                          style: TextStyle(
                            fontSize: AppTypography.fontSizeXS,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xs),

                    // Price
                    Row(
                      children: [
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: AppTypography.fontSizeMD,
                            fontWeight: AppTypography.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        if (product.hasDiscount) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '\$${product.originalPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: AppTypography.fontSizeXS,
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'No products found',
            style: TextStyle(
              fontSize: AppTypography.fontSizeXL,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(
            onPressed: _clearFilters,
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FilterBottomSheet(
        selectedCategory: _selectedCategory,
        sortBy: _sortBy,
        showOnlySale: _showOnlySale,
        showOnlyFeatured: _showOnlyFeatured,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        onApplyFilters: (filters) {
          setState(() {
            _selectedCategory = filters['category'];
            _sortBy = filters['sortBy'];
            _showOnlySale = filters['showOnlySale'];
            _showOnlyFeatured = filters['showOnlyFeatured'];
            _minPrice = filters['minPrice'];
            _maxPrice = filters['maxPrice'];
          });
          _applyFilters();
        },
        onClearFilters: _clearFilters,
      ),
    );
  }

  String _getCategoryName(ProductCategory category) {
    switch (category) {
      case ProductCategory.clothing:
        return 'Clothing';
      case ProductCategory.accessories:
        return 'Accessories';
      case ProductCategory.shoes:
        return 'Shoes';
      case ProductCategory.bags:
        return 'Bags';
      case ProductCategory.jewelry:
        return 'Jewelry';
      case ProductCategory.electronics:
        return 'Electronics';
      case ProductCategory.home:
        return 'Home';
      case ProductCategory.beauty:
        return 'Beauty';
      case ProductCategory.sports:
        return 'Sports';
      case ProductCategory.books:
        return 'Books';
    }
  }
}

class _FilterBottomSheet extends StatefulWidget {
  final ProductCategory? selectedCategory;
  final String sortBy;
  final bool showOnlySale;
  final bool showOnlyFeatured;
  final double minPrice;
  final double maxPrice;
  final Function(Map<String, dynamic>) onApplyFilters;
  final VoidCallback onClearFilters;

  const _FilterBottomSheet({
    required this.selectedCategory,
    required this.sortBy,
    required this.showOnlySale,
    required this.showOnlyFeatured,
    required this.minPrice,
    required this.maxPrice,
    required this.onApplyFilters,
    required this.onClearFilters,
  });

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late ProductCategory? _selectedCategory;
  late String _sortBy;
  late bool _showOnlySale;
  late bool _showOnlyFeatured;
  late double _minPrice;
  late double _maxPrice;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
    _sortBy = widget.sortBy;
    _showOnlySale = widget.showOnlySale;
    _showOnlyFeatured = widget.showOnlyFeatured;
    _minPrice = widget.minPrice;
    _maxPrice = widget.maxPrice;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeXL,
                  fontWeight: AppTypography.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _sortBy = 'name';
                    _showOnlySale = false;
                    _showOnlyFeatured = false;
                    _minPrice = 0;
                    _maxPrice = 1000;
                  });
                  widget.onClearFilters();
                  Navigator.of(context).pop();
                },
                child: const Text('Clear All'),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Sort by
          Text(
            'Sort By',
            style: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            value: _sortBy,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: const [
              DropdownMenuItem(value: 'name', child: Text('Name')),
              DropdownMenuItem(value: 'price_low', child: Text('Price: Low to High')),
              DropdownMenuItem(value: 'price_high', child: Text('Price: High to Low')),
              DropdownMenuItem(value: 'rating', child: Text('Rating')),
              DropdownMenuItem(value: 'newest', child: Text('Newest')),
            ],
            onChanged: (value) {
              setState(() {
                _sortBy = value!;
              });
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          // Filters
          Text(
            'Filters',
            style: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          
          CheckboxListTile(
            title: const Text('On Sale Only'),
            value: _showOnlySale,
            onChanged: (value) {
              setState(() {
                _showOnlySale = value!;
              });
            },
          ),
          
          CheckboxListTile(
            title: const Text('Featured Only'),
            value: _showOnlyFeatured,
            onChanged: (value) {
              setState(() {
                _showOnlyFeatured = value!;
              });
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          // Price range
          Text(
            'Price Range',
            style: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          
          RangeSlider(
            values: RangeValues(_minPrice, _maxPrice),
            min: 0,
            max: 1000,
            divisions: 20,
            labels: RangeLabels(
              '\$${_minPrice.toStringAsFixed(0)}',
              '\$${_maxPrice.toStringAsFixed(0)}',
            ),
            onChanged: (values) {
              setState(() {
                _minPrice = values.start;
                _maxPrice = values.end;
              });
            },
          ),

          const SizedBox(height: AppSpacing.xl),

          // Apply button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApplyFilters({
                  'category': _selectedCategory,
                  'sortBy': _sortBy,
                  'showOnlySale': _showOnlySale,
                  'showOnlyFeatured': _showOnlyFeatured,
                  'minPrice': _minPrice,
                  'maxPrice': _maxPrice,
                });
                Navigator.of(context).pop();
              },
              child: const Text('Apply Filters'),
            ),
          ),

          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}
