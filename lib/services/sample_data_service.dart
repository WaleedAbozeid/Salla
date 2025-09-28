import 'package:cloud_firestore/cloud_firestore.dart';

class SampleDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Sample products data
  static const List<Map<String, dynamic>> _sampleProducts = [
    {
      'name': 'Classic White T-Shirt',
      'description':
          'A comfortable and stylish white t-shirt made from 100% cotton. Perfect for everyday wear.',
      'brand': 'FashionCo',
      'category': 0, // clothing
      'images': [
        'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=500',
        'https://images.unsplash.com/photo-1503341504253-dff4815485f1?w=500',
      ],
      'price': 29.99,
      'originalPrice': 39.99,
      'discountPercentage': 25.0,
      'availableSizes': [0, 1, 2, 3, 4], // xs, s, m, l, xl
      'availableColors': [8, 9], // black, white
      'stock': {
        'xs_black': 10,
        's_black': 15,
        'm_black': 20,
        'l_black': 15,
        'xl_black': 10,
        'xs_white': 8,
        's_white': 12,
        'm_white': 18,
        'l_white': 12,
        'xl_white': 8,
      },
      'rating': 4.5,
      'reviewCount': 128,
      'tags': ['cotton', 'casual', 'basic'],
      'isActive': true,
      'isFeatured': true,
      'isOnSale': true,
      'sellerId': 'seller1',
      'specifications': {
        'Material': '100% Cotton',
        'Care Instructions': 'Machine wash cold',
        'Fit': 'Regular',
        'Origin': 'Made in USA',
      },
      'reviews': [
        {
          'id': 'review1',
          'userId': 'user1',
          'userName': 'John Doe',
          'userPhoto':
              'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=100',
          'rating': 5.0,
          'comment':
              'Great quality t-shirt! Very comfortable and fits perfectly.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-15T10:30:00Z',
          'helpful': {},
        },
        {
          'id': 'review2',
          'userId': 'user2',
          'userName': 'Jane Smith',
          'userPhoto':
              'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=100',
          'rating': 4.0,
          'comment':
              'Good quality but runs a bit small. Size up if you prefer loose fit.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-10T14:20:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Premium Leather Jacket',
      'description':
          'Handcrafted leather jacket with premium quality leather. Perfect for a stylish look.',
      'brand': 'LeatherCraft',
      'category': 0, // clothing
      'images': [
        'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500',
        'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500',
      ],
      'price': 299.99,
      'originalPrice': 399.99,
      'discountPercentage': 25.0,
      'availableSizes': [1, 2, 3, 4, 5], // s, m, l, xl, xxl
      'availableColors': [7, 8], // black, brown
      'stock': {
        's_black': 5,
        'm_black': 8,
        'l_black': 6,
        'xl_black': 4,
        'xxl_black': 2,
        's_brown': 3,
        'm_brown': 5,
        'l_brown': 4,
        'xl_brown': 2,
        'xxl_brown': 1,
      },
      'rating': 4.8,
      'reviewCount': 89,
      'tags': ['leather', 'premium', 'jacket'],
      'isActive': true,
      'isFeatured': true,
      'isOnSale': true,
      'sellerId': 'seller2',
      'specifications': {
        'Material': '100% Genuine Leather',
        'Care Instructions': 'Professional leather cleaning only',
        'Fit': 'Slim',
        'Origin': 'Handcrafted in Italy',
      },
      'reviews': [
        {
          'id': 'review3',
          'userId': 'user3',
          'userName': 'Mike Johnson',
          'userPhoto':
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100',
          'rating': 5.0,
          'comment':
              'Absolutely stunning jacket! The leather quality is exceptional.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-20T09:15:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Wireless Bluetooth Headphones',
      'description':
          'High-quality wireless headphones with noise cancellation and 30-hour battery life.',
      'brand': 'TechSound',
      'category': 5, // electronics
      'images': [
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
        'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=500',
      ],
      'price': 199.99,
      'originalPrice': 249.99,
      'discountPercentage': 20.0,
      'availableSizes': [7], // oneSize
      'availableColors': [7, 8, 9], // black, white, gray
      'stock': {'oneSize_black': 25, 'oneSize_white': 20, 'oneSize_gray': 15},
      'rating': 4.6,
      'reviewCount': 256,
      'tags': ['wireless', 'bluetooth', 'noise-cancellation'],
      'isActive': true,
      'isFeatured': true,
      'isOnSale': true,
      'sellerId': 'seller3',
      'specifications': {
        'Battery Life': '30 hours',
        'Connectivity': 'Bluetooth 5.0',
        'Noise Cancellation': 'Active',
        'Water Resistance': 'IPX4',
      },
      'reviews': [
        {
          'id': 'review4',
          'userId': 'user4',
          'userName': 'Sarah Wilson',
          'userPhoto':
              'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=100',
          'rating': 4.5,
          'comment':
              'Great sound quality and comfortable to wear for long periods.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-18T16:45:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Designer Handbag',
      'description':
          'Elegant designer handbag made from premium materials. Perfect for any occasion.',
      'brand': 'LuxuryBags',
      'category': 3, // bags
      'images': [
        'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=500',
        'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=500',
      ],
      'price': 599.99,
      'originalPrice': 799.99,
      'discountPercentage': 25.0,
      'availableSizes': [7], // oneSize
      'availableColors': [7, 8, 10], // black, white, brown
      'stock': {'oneSize_black': 8, 'oneSize_white': 6, 'oneSize_brown': 4},
      'rating': 4.7,
      'reviewCount': 67,
      'tags': ['designer', 'luxury', 'handbag'],
      'isActive': true,
      'isFeatured': true,
      'isOnSale': true,
      'sellerId': 'seller4',
      'specifications': {
        'Material': 'Premium Leather',
        'Dimensions': '12" x 8" x 6"',
        'Closure': 'Magnetic Snap',
        'Origin': 'Made in France',
      },
      'reviews': [
        {
          'id': 'review5',
          'userId': 'user5',
          'userName': 'Emma Davis',
          'userPhoto':
              'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=100',
          'rating': 5.0,
          'comment':
              'Beautiful bag! The quality is outstanding and it looks even better in person.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-22T11:30:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Running Shoes',
      'description':
          'Comfortable running shoes with advanced cushioning technology for long-distance running.',
      'brand': 'SportMax',
      'category': 2, // shoes
      'images': [
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500',
        'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=500',
      ],
      'price': 129.99,
      'originalPrice': 159.99,
      'discountPercentage': 18.75,
      'availableSizes': [1, 2, 3, 4, 5, 6], // s, m, l, xl, xxl, xxxl
      'availableColors': [7, 8, 0], // black, white, red
      'stock': {
        's_black': 12,
        'm_black': 15,
        'l_black': 18,
        'xl_black': 12,
        'xxl_black': 8,
        'xxxl_black': 5,
        's_white': 10,
        'm_white': 12,
        'l_white': 15,
        'xl_white': 10,
        'xxl_white': 6,
        'xxxl_white': 4,
        's_red': 8,
        'm_red': 10,
        'l_red': 12,
        'xl_red': 8,
        'xxl_red': 5,
        'xxxl_red': 3,
      },
      'rating': 4.4,
      'reviewCount': 189,
      'tags': ['running', 'sports', 'comfortable'],
      'isActive': true,
      'isFeatured': false,
      'isOnSale': true,
      'sellerId': 'seller5',
      'specifications': {
        'Material': 'Mesh Upper with Rubber Sole',
        'Weight': '280g',
        'Cushioning': 'Advanced Air Technology',
        'Origin': 'Made in Vietnam',
      },
      'reviews': [
        {
          'id': 'review6',
          'userId': 'user6',
          'userName': 'David Brown',
          'userPhoto':
              'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=100',
          'rating': 4.0,
          'comment':
              'Good running shoes with decent cushioning. Comfortable for daily runs.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-16T13:20:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Smart Watch',
      'description':
          'Feature-rich smartwatch with health monitoring, GPS, and 7-day battery life.',
      'brand': 'TechWear',
      'category': 5, // electronics
      'images': [
        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500',
        'https://images.unsplash.com/photo-1434493789847-2f02dc6ca35d?w=500',
      ],
      'price': 399.99,
      'originalPrice': 499.99,
      'discountPercentage': 20.0,
      'availableSizes': [7], // oneSize
      'availableColors': [7, 8, 9], // black, white, gray
      'stock': {'oneSize_black': 20, 'oneSize_white': 15, 'oneSize_gray': 12},
      'rating': 4.5,
      'reviewCount': 312,
      'tags': ['smartwatch', 'fitness', 'gps'],
      'isActive': true,
      'isFeatured': true,
      'isOnSale': true,
      'sellerId': 'seller6',
      'specifications': {
        'Display': '1.4" AMOLED',
        'Battery Life': '7 days',
        'Water Resistance': '5ATM',
        'Connectivity': 'Bluetooth, WiFi, GPS',
      },
      'reviews': [
        {
          'id': 'review7',
          'userId': 'user7',
          'userName': 'Lisa Anderson',
          'userPhoto':
              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100',
          'rating': 4.5,
          'comment':
              'Excellent smartwatch! Great battery life and accurate health tracking.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-19T08:45:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Cotton Summer Dress',
      'description':
          'Lightweight cotton dress perfect for summer. Comfortable and stylish design.',
      'brand': 'SummerStyle',
      'category': 0, // clothing
      'images': [
        'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=500',
        'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=500',
      ],
      'price': 79.99,
      'originalPrice': 99.99,
      'discountPercentage': 20.0,
      'availableSizes': [0, 1, 2, 3, 4], // xs, s, m, l, xl
      'availableColors': [1, 2, 3, 4], // blue, green, yellow, orange
      'stock': {
        'xs_blue': 8,
        's_blue': 12,
        'm_blue': 15,
        'l_blue': 10,
        'xl_blue': 6,
        'xs_green': 6,
        's_green': 10,
        'm_green': 12,
        'l_green': 8,
        'xl_green': 5,
        'xs_yellow': 5,
        's_yellow': 8,
        'm_yellow': 10,
        'l_yellow': 6,
        'xl_yellow': 4,
        'xs_orange': 4,
        's_orange': 6,
        'm_orange': 8,
        'l_orange': 5,
        'xl_orange': 3,
      },
      'rating': 4.3,
      'reviewCount': 145,
      'tags': ['summer', 'cotton', 'dress'],
      'isActive': true,
      'isFeatured': false,
      'isOnSale': true,
      'sellerId': 'seller7',
      'specifications': {
        'Material': '100% Cotton',
        'Care Instructions': 'Machine wash cold',
        'Fit': 'Relaxed',
        'Length': 'Knee Length',
      },
      'reviews': [
        {
          'id': 'review8',
          'userId': 'user8',
          'userName': 'Maria Garcia',
          'userPhoto':
              'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=100',
          'rating': 4.0,
          'comment':
              'Cute dress! Perfect for summer. The fabric is soft and comfortable.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-17T15:10:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Gold Necklace',
      'description':
          'Elegant gold necklace with intricate design. Perfect for special occasions.',
      'brand': 'GoldCraft',
      'category': 4, // jewelry
      'images': [
        'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=500',
        'https://images.unsplash.com/photo-1605100804763-247f67b3557e?w=500',
      ],
      'price': 899.99,
      'originalPrice': 1199.99,
      'discountPercentage': 25.0,
      'availableSizes': [7], // oneSize
      'availableColors': [12, 13], // gold, silver
      'stock': {'oneSize_gold': 5, 'oneSize_silver': 3},
      'rating': 4.9,
      'reviewCount': 43,
      'tags': ['gold', 'jewelry', 'luxury'],
      'isActive': true,
      'isFeatured': true,
      'isOnSale': true,
      'sellerId': 'seller8',
      'specifications': {
        'Material': '18K Gold',
        'Chain Length': '16 inches',
        'Clasp': 'Spring Ring',
        'Origin': 'Handcrafted in Turkey',
      },
      'reviews': [
        {
          'id': 'review9',
          'userId': 'user9',
          'userName': 'Sophie Taylor',
          'userPhoto':
              'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=100',
          'rating': 5.0,
          'comment':
              'Absolutely stunning necklace! The craftsmanship is exceptional.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-21T12:00:00Z',
          'helpful': {},
        },
      ],
    },
    {
      'name': 'Yoga Mat',
      'description':
          'Premium yoga mat with excellent grip and cushioning. Perfect for all yoga practices.',
      'brand': 'ZenFit',
      'category': 8, // sports
      'images': [
        'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=500',
        'https://images.unsplash.com/photo-1506629905607-5b0b0b5b5b5b?w=500',
      ],
      'price': 49.99,
      'originalPrice': 69.99,
      'discountPercentage': 28.57,
      'availableSizes': [7], // oneSize
      'availableColors': [1, 2, 7, 8], // blue, green, black, white
      'stock': {
        'oneSize_blue': 15,
        'oneSize_green': 12,
        'oneSize_black': 18,
        'oneSize_white': 10,
      },
      'rating': 4.6,
      'reviewCount': 198,
      'tags': ['yoga', 'fitness', 'mat'],
      'isActive': true,
      'isFeatured': false,
      'isOnSale': true,
      'sellerId': 'seller9',
      'specifications': {
        'Material': 'TPE (Thermoplastic Elastomer)',
        'Thickness': '6mm',
        'Dimensions': '72" x 24"',
        'Weight': '2.5 lbs',
      },
      'reviews': [
        {
          'id': 'review10',
          'userId': 'user10',
          'userName': 'Alex Chen',
          'userPhoto':
              'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=100',
          'rating': 4.5,
          'comment':
              'Great yoga mat! Excellent grip and comfortable cushioning.',
          'images': [],
          'isVerified': true,
          'createdAt': '2024-01-14T17:30:00Z',
          'helpful': {},
        },
      ],
    },
  ];

  // Add sample products to Firestore
  Future<void> addSampleProducts() async {
    try {
      for (var productData in _sampleProducts) {
        // Add timestamps
        productData['createdAt'] = DateTime.now();
        productData['updatedAt'] = DateTime.now();

        // Convert review timestamps
        if (productData['reviews'] != null) {
          for (var review in productData['reviews']) {
            review['createdAt'] = DateTime.parse(review['createdAt']);
          }
        }

        await _firestore.collection('products').add(productData);
      }

      print('Sample products added successfully!');
    } catch (e) {
      print('Error adding sample products: $e');
      rethrow;
    }
  }

  // Add sample categories
  Future<void> addSampleCategories() async {
    try {
      final List<Map<String, dynamic>> categories = [
        {
          'name': 'Clothing',
          'icon': 'checkroom',
          'description': 'Fashion and apparel',
        },
        {
          'name': 'Accessories',
          'icon': 'watch',
          'description': 'Fashion accessories',
        },
        {
          'name': 'Shoes',
          'icon': 'sports_baseball',
          'description': 'Footwear for all occasions',
        },
        {
          'name': 'Bags',
          'icon': 'shopping_bag',
          'description': 'Handbags and luggage',
        },
        {
          'name': 'Jewelry',
          'icon': 'diamond',
          'description': 'Fine jewelry and accessories',
        },
        {
          'name': 'Electronics',
          'icon': 'phone_android',
          'description': 'Electronic devices and gadgets',
        },
        {
          'name': 'Home',
          'icon': 'home',
          'description': 'Home and living products',
        },
        {
          'name': 'Beauty',
          'icon': 'face',
          'description': 'Beauty and personal care',
        },
        {
          'name': 'Sports',
          'icon': 'sports_soccer',
          'description': 'Sports and fitness equipment',
        },
        {
          'name': 'Books',
          'icon': 'menu_book',
          'description': 'Books and educational materials',
        },
      ];

      for (var category in categories) {
        category['createdAt'] = DateTime.now();
        category['updatedAt'] = DateTime.now();
        category['isActive'] = true;

        await _firestore.collection('categories').add(category);
      }

      print('Sample categories added successfully!');
    } catch (e) {
      print('Error adding sample categories: $e');
      rethrow;
    }
  }

  // Clear all products (for testing)
  Future<void> clearAllProducts() async {
    try {
      final batch = _firestore.batch();
      final productsSnapshot = await _firestore.collection('products').get();

      for (var doc in productsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('All products cleared successfully!');
    } catch (e) {
      print('Error clearing products: $e');
      rethrow;
    }
  }

  // Clear all categories (for testing)
  Future<void> clearAllCategories() async {
    try {
      final batch = _firestore.batch();
      final categoriesSnapshot = await _firestore
          .collection('categories')
          .get();

      for (var doc in categoriesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('All categories cleared successfully!');
    } catch (e) {
      print('Error clearing categories: $e');
      rethrow;
    }
  }
}
