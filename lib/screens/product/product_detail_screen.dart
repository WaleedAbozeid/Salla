import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/models/product_model.dart';
import 'package:salla/models/cart_model.dart';
import 'package:salla/providers/auth_provider.dart';
import 'package:salla/providers/cart_provider.dart';
import 'package:salla/providers/product_provider.dart';
import 'package:salla/screens/auth/login_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentImageIndex = 0;
  ProductSize? _selectedSize;
  ProductColor? _selectedColor;
  int _quantity = 1;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProduct();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    await productProvider.getProductById(widget.productId);
  }

  void _addToCart() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Check if user is authenticated
    if (!authProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to add items to cart'),
          backgroundColor: AppColors.warning,
          action: SnackBarAction(
            label: 'Sign In',
            textColor: AppColors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ),
      );
      return;
    }

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );

    if (productProvider.selectedProduct != null) {
      final product = productProvider.selectedProduct!;
      final cartItem = CartItem(
        id: '${product.id}_${_selectedSize?.name ?? 'default'}_${_selectedColor?.name ?? 'default'}',
        productId: product.id,
        productName: product.name,
        productImage: product.images.isNotEmpty ? product.images.first : '',
        price: product.price,
        size: _selectedSize,
        color: _selectedColor,
        quantity: _quantity,
        addedAt: DateTime.now(),
        sellerId: product.sellerId,
      );

      cartProvider.addToCart(cartItem);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added to cart'),
          backgroundColor: AppColors.success,
          action: SnackBarAction(
            label: 'View Cart',
            textColor: AppColors.white,
            onPressed: () {
              // Navigate to cart screen
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        if (productProvider.isLoading) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (productProvider.selectedProduct == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Product not found')),
          );
        }

        final product = productProvider.selectedProduct!;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              // App Bar with images
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      // Image carousel
                      CarouselSlider(
                        options: CarouselOptions(
                          height: 400,
                          viewportFraction: 1.0,
                          enableInfiniteScroll: product.images.length > 1,
                          onPageChanged: (index, reason) {
                            setState(() {
                              _currentImageIndex = index;
                            });
                          },
                        ),
                        items: product.images.map((imageUrl) {
                          return CachedNetworkImage(
                            imageUrl: imageUrl,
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
                                size: 50,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      // Image indicators
                      if (product.images.length > 1)
                        Positioned(
                          bottom: 20,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: product.images.asMap().entries.map((
                              entry,
                            ) {
                              return Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _currentImageIndex == entry.key
                                      ? AppColors.white
                                      : AppColors.white.withOpacity(0.5),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? AppColors.error : AppColors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _isFavorite = !_isFavorite;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: AppColors.white),
                    onPressed: () {
                      // Share functionality
                    },
                  ),
                ],
              ),

              // Product details
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product title and brand
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: TextStyle(
                                  fontSize: AppTypography.fontSizeXL,
                                  fontWeight: AppTypography.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppBorderRadius.sm,
                                ),
                              ),
                              child: Text(
                                product.brand,
                                style: TextStyle(
                                  fontSize: AppTypography.fontSizeSM,
                                  fontWeight: AppTypography.medium,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        // Rating and reviews
                        Row(
                          children: [
                            RatingBarIndicator(
                              rating: product.rating,
                              itemBuilder: (context, index) => const Icon(
                                Icons.star,
                                color: AppColors.warning,
                              ),
                              itemCount: 5,
                              itemSize: 16,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)',
                              style: TextStyle(
                                fontSize: AppTypography.fontSizeSM,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // Price
                        Row(
                          children: [
                            Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: AppTypography.fontSizeXXL,
                                fontWeight: AppTypography.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (product.hasDiscount) ...[
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                '\$${product.originalPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: AppTypography.fontSizeLG,
                                  decoration: TextDecoration.lineThrough,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  borderRadius: BorderRadius.circular(
                                    AppBorderRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  '-${product.discountPercentage.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    fontSize: AppTypography.fontSizeSM,
                                    fontWeight: AppTypography.medium,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // Size selection
                        if (product.availableSizes.isNotEmpty) ...[
                          Text(
                            'Size',
                            style: TextStyle(
                              fontSize: AppTypography.fontSizeMD,
                              fontWeight: AppTypography.semiBold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: product.availableSizes.map((size) {
                              final isSelected = _selectedSize == size;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedSize = size;
                                  });
                                },
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.lightGray,
                                      width: isSelected ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppBorderRadius.md,
                                    ),
                                    color: isSelected
                                        ? AppColors.primary.withOpacity(0.1)
                                        : AppColors.white,
                                  ),
                                  child: Center(
                                    child: Text(
                                      size.name.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: AppTypography.fontSizeSM,
                                        fontWeight: AppTypography.medium,
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],

                        // Color selection
                        if (product.availableColors.isNotEmpty) ...[
                          Text(
                            'Color',
                            style: TextStyle(
                              fontSize: AppTypography.fontSizeMD,
                              fontWeight: AppTypography.semiBold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: product.availableColors.map((color) {
                              final isSelected = _selectedColor == color;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedColor = color;
                                  });
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: _getColorFromEnum(color),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.lightGray,
                                      width: isSelected ? 3 : 1,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: AppColors.white,
                                          size: 20,
                                        )
                                      : null,
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],

                        // Quantity selector
                        Row(
                          children: [
                            Text(
                              'Quantity',
                              style: TextStyle(
                                fontSize: AppTypography.fontSizeMD,
                                fontWeight: AppTypography.semiBold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _quantity > 1
                                      ? () {
                                          setState(() {
                                            _quantity--;
                                          });
                                        }
                                      : null,
                                  icon: const Icon(Icons.remove),
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.lightGray,
                                    foregroundColor: AppColors.textPrimary,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                  ),
                                  child: Text(
                                    _quantity.toString(),
                                    style: TextStyle(
                                      fontSize: AppTypography.fontSizeLG,
                                      fontWeight: AppTypography.semiBold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _quantity++;
                                    });
                                  },
                                  icon: const Icon(Icons.add),
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.xl),

                        // Add to cart button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _addToCart,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.lg,
                              ),
                            ),
                            child: const Text('Add to Cart'),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // Tabs for description, reviews, etc.
                        TabBar(
                          controller: _tabController,
                          tabs: const [
                            Tab(text: 'Description'),
                            Tab(text: 'Reviews'),
                            Tab(text: 'Specifications'),
                          ],
                        ),

                        SizedBox(
                          height: 300,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              // Description tab
                              SingleChildScrollView(
                                child: Text(
                                  product.description,
                                  style: TextStyle(
                                    fontSize: AppTypography.fontSizeMD,
                                    color: AppColors.textPrimary,
                                    height: 1.5,
                                  ),
                                ),
                              ),

                              // Reviews tab
                              _buildReviewsTab(product),

                              // Specifications tab
                              _buildSpecificationsTab(product),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReviewsTab(ProductModel product) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.reviews.isEmpty)
            Center(
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xxl),
                  Icon(Icons.reviews, size: 50, color: AppColors.textSecondary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No reviews yet',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeLG,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Be the first to review this product',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeMD,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ...product.reviews.map((review) => _buildReviewCard(review)),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: review.userPhoto.isNotEmpty
                    ? CachedNetworkImageProvider(review.userPhoto)
                    : null,
                child: review.userPhoto.isEmpty
                    ? Text(
                        review.userName.isNotEmpty
                            ? review.userName[0].toUpperCase()
                            : 'U',
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: TextStyle(
                        fontSize: AppTypography.fontSizeMD,
                        fontWeight: AppTypography.semiBold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    RatingBarIndicator(
                      rating: review.rating,
                      itemBuilder: (context, index) =>
                          const Icon(Icons.star, color: AppColors.warning),
                      itemCount: 5,
                      itemSize: 14,
                    ),
                  ],
                ),
              ),
              if (review.isVerified)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  ),
                  child: Text(
                    'Verified',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeXS,
                      color: AppColors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
          if (review.images.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: review.images.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: EdgeInsets.only(right: AppSpacing.sm),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                      child: CachedNetworkImage(
                        imageUrl: review.images[index],
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpecificationsTab(ProductModel product) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.specifications.isEmpty)
            Center(
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xxl),
                  Icon(
                    Icons.info_outline,
                    size: 50,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No specifications available',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeLG,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ...product.specifications.entries.map((entry) {
              return Container(
                margin: EdgeInsets.only(bottom: AppSpacing.sm),
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppBorderRadius.md),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: AppTypography.fontSizeMD,
                          fontWeight: AppTypography.medium,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        entry.value.toString(),
                        style: TextStyle(
                          fontSize: AppTypography.fontSizeMD,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Color _getColorFromEnum(ProductColor color) {
    switch (color) {
      case ProductColor.red:
        return Colors.red;
      case ProductColor.blue:
        return Colors.blue;
      case ProductColor.green:
        return Colors.green;
      case ProductColor.yellow:
        return Colors.yellow;
      case ProductColor.orange:
        return Colors.orange;
      case ProductColor.purple:
        return Colors.purple;
      case ProductColor.pink:
        return Colors.pink;
      case ProductColor.black:
        return Colors.black;
      case ProductColor.white:
        return Colors.white;
      case ProductColor.gray:
        return Colors.grey;
      case ProductColor.brown:
        return Colors.brown;
      case ProductColor.navy:
        return Colors.indigo;
      case ProductColor.beige:
        return Colors.brown.shade200;
      case ProductColor.gold:
        return Colors.amber;
      case ProductColor.silver:
        return Colors.grey.shade400;
    }
  }
}
