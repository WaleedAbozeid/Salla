import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/providers/cart_provider.dart';
import 'package:salla/providers/auth_provider.dart';
import 'package:salla/screens/shop/shop_screen.dart';
import 'package:salla/screens/cart/cart_screen.dart';
import 'package:salla/screens/profile/profile_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return Consumer2<CartProvider, AuthProvider>(
      builder: (context, cartProvider, authProvider, child) {
        return AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                ),
                child: const Icon(
                  Icons.shopping_bag,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                AppConstants.appName,
                style: TextStyle(
                  fontSize: AppTypography.fontSizeLG,
                  fontWeight: AppTypography.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          actions: [
            // Search Button
            IconButton(
              icon: Icon(
                Icons.search,
                color: AppColors.textPrimary,
                size: 24,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ShopScreen(),
                  ),
                );
              },
            ),

            // Notifications Button
            IconButton(
              icon: Icon(
                Icons.notifications_outlined,
                color: AppColors.textPrimary,
                size: 24,
              ),
              onPressed: () {
                // Navigate to notifications screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notifications feature coming soon!'),
                    backgroundColor: AppColors.warning,
                  ),
                );
              },
            ),

            // Cart Button with Badge
            Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.shopping_cart_outlined,
                    color: AppColors.textPrimary,
                    size: 24,
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CartScreen(),
                      ),
                    );
                  },
                ),
                if (cartProvider.totalItems > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.white,
                          width: 1,
                        ),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        cartProvider.totalItems > 99
                            ? '99+'
                            : cartProvider.totalItems.toString(),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: AppTypography.fontSizeXS,
                          fontWeight: AppTypography.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),

            // Profile Button
            Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: IconButton(
                icon: authProvider.isAuthenticated && authProvider.user!.photoUrl.isNotEmpty
                    ? CircleAvatar(
                        radius: 16,
                        backgroundImage: CachedNetworkImageProvider(
                          authProvider.user!.photoUrl,
                        ),
                        child: authProvider.user!.photoUrl.isEmpty
                            ? Text(
                                authProvider.user!.displayName.isNotEmpty
                                    ? authProvider.user!.displayName[0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: AppTypography.fontSizeSM,
                                  fontWeight: AppTypography.medium,
                                ),
                              )
                            : null,
                      )
                    : CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          authProvider.isAuthenticated && authProvider.user!.displayName.isNotEmpty
                              ? authProvider.user!.displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: AppTypography.fontSizeSM,
                            fontWeight: AppTypography.medium,
                          ),
                        ),
                      ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}