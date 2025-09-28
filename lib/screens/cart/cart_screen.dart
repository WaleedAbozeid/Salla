import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/models/cart_model.dart';
import 'package:salla/providers/auth_provider.dart';
import 'package:salla/providers/cart_provider.dart';
import 'package:salla/screens/auth/login_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    await cartProvider.loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Check if user is authenticated
        if (!authProvider.isAuthenticated) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Shopping Cart')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.login, size: 100, color: AppColors.textSecondary),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Please sign in to view your cart',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeXL,
                      fontWeight: AppTypography.semiBold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'You need to be logged in to access your shopping cart',
                    style: TextStyle(
                      fontSize: AppTypography.fontSizeMD,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Shopping Cart'),
            actions: [
              Consumer<CartProvider>(
                builder: (context, cartProvider, child) {
                  if (cartProvider.cart?.isEmpty ?? true) {
                    return const SizedBox.shrink();
                  }
                  return TextButton(
                    onPressed: () {
                      _showClearCartDialog();
                    },
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: AppTypography.fontSizeMD,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Consumer<CartProvider>(
            builder: (context, cartProvider, child) {
              if (cartProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (cartProvider.cart?.isEmpty ?? true) {
                return _buildEmptyCart();
              }

              return Column(
                children: [
                  // Cart items list
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.all(AppSpacing.md),
                      itemCount: cartProvider.cart?.items.length ?? 0,
                      itemBuilder: (context, index) {
                        final item = cartProvider.cart!.items[index];
                        return _buildCartItem(item, cartProvider);
                      },
                    ),
                  ),

                  // Cart summary
                  _buildCartSummary(cartProvider),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 100,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: AppTypography.fontSizeXL,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Add some products to get started',
            style: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(
            onPressed: () {
              // Navigate to shop
              Navigator.of(context).pop();
            },
            child: const Text('Start Shopping'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem item, CartProvider cartProvider) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        boxShadow: AppShadows.small,
      ),
      child: Row(
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
            child: CachedNetworkImage(
              imageUrl: item.productImage,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 80,
                height: 80,
                color: AppColors.lightGray,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                width: 80,
                height: 80,
                color: AppColors.lightGray,
                child: const Icon(
                  Icons.image_not_supported,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: TextStyle(
                    fontSize: AppTypography.fontSizeMD,
                    fontWeight: AppTypography.semiBold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: AppTypography.fontSizeLG,
                    fontWeight: AppTypography.bold,
                    color: AppColors.primary,
                  ),
                ),
                if (item.size != null || item.color != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      if (item.size != null)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightGray,
                            borderRadius: BorderRadius.circular(
                              AppBorderRadius.sm,
                            ),
                          ),
                          child: Text(
                            'Size: ${item.size!.name.toUpperCase()}',
                            style: TextStyle(
                              fontSize: AppTypography.fontSizeXS,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      if (item.color != null)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightGray,
                            borderRadius: BorderRadius.circular(
                              AppBorderRadius.sm,
                            ),
                          ),
                          child: Text(
                            'Color: ${item.color!.name}',
                            style: TextStyle(
                              fontSize: AppTypography.fontSizeXS,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Quantity controls
          Column(
            children: [
              // Quantity selector
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: item.quantity > 1
                        ? () {
                            cartProvider.updateQuantity(
                              item.id,
                              item.quantity - 1,
                            );
                          }
                        : null,
                    icon: const Icon(Icons.remove),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.lightGray,
                      foregroundColor: AppColors.textPrimary,
                      minimumSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Text(
                      item.quantity.toString(),
                      style: TextStyle(
                        fontSize: AppTypography.fontSizeMD,
                        fontWeight: AppTypography.semiBold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      cartProvider.updateQuantity(item.id, item.quantity + 1);
                    },
                    icon: const Icon(Icons.add),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      minimumSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              // Remove button
              IconButton(
                onPressed: () {
                  _showRemoveItemDialog(item, cartProvider);
                },
                icon: const Icon(Icons.delete_outline),
                style: IconButton.styleFrom(foregroundColor: AppColors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartSummary(CartProvider cartProvider) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Summary details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeMD,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '\$${(cartProvider.cart?.totalPrice ?? 0.0).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeMD,
                  fontWeight: AppTypography.semiBold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shipping',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeMD,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'Free',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeMD,
                  fontWeight: AppTypography.semiBold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tax',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeMD,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '\$${((cartProvider.cart?.totalPrice ?? 0.0) * 0.1).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeMD,
                  fontWeight: AppTypography.semiBold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeLG,
                  fontWeight: AppTypography.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '\$${((cartProvider.cart?.totalPrice ?? 0.0) * 1.1).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeLG,
                  fontWeight: AppTypography.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Checkout button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                _proceedToCheckout();
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              ),
              child: const Text('Proceed to Checkout'),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Continue shopping button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Continue Shopping'),
            ),
          ),
        ],
      ),
    );
  }

  void _showRemoveItemDialog(CartItem item, CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text(
          'Are you sure you want to remove "${item.productName}" from your cart?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              cartProvider.removeFromCart(item.id);
              Navigator.of(context).pop();
            },
            child: Text('Remove', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text(
          'Are you sure you want to remove all items from your cart?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final cartProvider = Provider.of<CartProvider>(
                context,
                listen: false,
              );
              cartProvider.clearCart();
              Navigator.of(context).pop();
            },
            child: Text('Clear All', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _proceedToCheckout() {
    // Navigate to checkout screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Checkout functionality will be implemented soon'),
        backgroundColor: AppColors.warning,
      ),
    );
  }
}
