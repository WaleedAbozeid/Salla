import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/providers/cart_provider.dart';
import 'package:salla/screens/home/widgets/home_app_bar.dart';
import 'package:salla/screens/home/widgets/home_banner.dart';
import 'package:salla/screens/home/widgets/product_categories.dart';
import 'package:salla/screens/home/widgets/featured_products.dart';
import 'package:salla/screens/home/widgets/sale_products.dart';
import 'package:salla/screens/home/widgets/new_arrivals.dart';
import 'package:salla/screens/shop/shop_screen.dart';
import 'package:salla/screens/cart/cart_screen.dart';
import 'package:salla/screens/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeContent(),
    const ShopScreen(),
    const CartScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Skip loading data to avoid Firebase issues
    // _loadInitialData();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.store_outlined),
            activeIcon: Icon(Icons.store),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart_outlined),
                Consumer<CartProvider>(
                  builder: (context, cartProvider, child) {
                    if (cartProvider.totalItems > 0) {
                      return Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
            activeIcon: Stack(
              children: [
                const Icon(Icons.shopping_cart),
                Consumer<CartProvider>(
                  builder: (context, cartProvider, child) {
                    if (cartProvider.totalItems > 0) {
                      return Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const HomeAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            const HomeBanner(),

            // Categories
            const ProductCategories(),

            // Featured Products
            const FeaturedProducts(),

            // Sale Products
            const SaleProducts(),

            // New Arrivals
            const NewArrivals(),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
