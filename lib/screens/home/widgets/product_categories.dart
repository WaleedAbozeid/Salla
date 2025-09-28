import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/providers/product_provider.dart';
import 'package:salla/screens/shop/shop_screen.dart';

class ProductCategories extends StatelessWidget {
  const ProductCategories({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        if (productProvider.isLoadingCategories) {
          return Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: AppTypography.fontSizeLG,
                    fontWeight: AppTypography.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 80,
                        margin: EdgeInsets.only(right: AppSpacing.md),
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.lightGray,
                                borderRadius: BorderRadius.circular(AppBorderRadius.md),
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              height: 12,
                              width: 50,
                              decoration: BoxDecoration(
                                color: AppColors.lightGray,
                                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        }

        if (productProvider.categories.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeLG,
                      fontWeight: AppTypography.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ShopScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'View All',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: AppTypography.medium,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: productProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = productProvider.categories[index];
                    return _buildCategoryCard(context, category);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryCard(BuildContext context, category) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const ShopScreen(),
          ),
        );
      },
      child: Container(
        width: 80,
        margin: EdgeInsets.only(right: AppSpacing.md),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.primary.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Icon(
                _getCategoryIcon(category),
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _getCategoryName(category),
              style: TextStyle(
                fontSize: AppTypography.fontSizeSM,
                fontWeight: AppTypography.medium,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(category) {
    switch (category.toString()) {
      case 'ProductCategory.clothing':
        return Icons.checkroom;
      case 'ProductCategory.accessories':
        return Icons.watch;
      case 'ProductCategory.shoes':
        return Icons.sports_baseball;
      case 'ProductCategory.bags':
        return Icons.shopping_bag;
      case 'ProductCategory.jewelry':
        return Icons.diamond;
      case 'ProductCategory.electronics':
        return Icons.phone_android;
      case 'ProductCategory.home':
        return Icons.home;
      case 'ProductCategory.beauty':
        return Icons.face;
      case 'ProductCategory.sports':
        return Icons.sports_soccer;
      case 'ProductCategory.books':
        return Icons.menu_book;
      default:
        return Icons.category;
    }
  }

  String _getCategoryName(category) {
    switch (category.toString()) {
      case 'ProductCategory.clothing':
        return 'Clothing';
      case 'ProductCategory.accessories':
        return 'Accessories';
      case 'ProductCategory.shoes':
        return 'Shoes';
      case 'ProductCategory.bags':
        return 'Bags';
      case 'ProductCategory.jewelry':
        return 'Jewelry';
      case 'ProductCategory.electronics':
        return 'Electronics';
      case 'ProductCategory.home':
        return 'Home';
      case 'ProductCategory.beauty':
        return 'Beauty';
      case 'ProductCategory.sports':
        return 'Sports';
      case 'ProductCategory.books':
        return 'Books';
      default:
        return 'Category';
    }
  }
}
