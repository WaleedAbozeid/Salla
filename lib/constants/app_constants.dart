import 'package:flutter/material.dart';

// App Colors
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF4A90E2); // Royal Blue
  static const Color primaryLight = Color(0xFF6BA3E8);
  static const Color primaryDark = Color(0xFF2E5BBA);

  // Secondary Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF2F2F2);
  static const Color mediumGray = Color(0xFFBDBDBD);
  static const Color darkGray = Color(0xFF757575);

  // Status Colors
  static const Color success = Color(0xFF7ED321); // Green
  static const Color warning = Color(0xFFF5A623); // Orange
  static const Color error = Color(0xFFD0021B); // Red

  // Background Colors
  static const Color background = Color(0xFFF8F9FA);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFBDBDBD);
}

// App Typography
class AppTypography {
  static const String fontFamily = 'Poppins';

  // Font Sizes
  static const double fontSizeXS = 12.0;
  static const double fontSizeSM = 14.0;
  static const double fontSizeMD = 16.0;
  static const double fontSizeLG = 18.0;
  static const double fontSizeXL = 20.0;
  static const double fontSizeXXL = 24.0;
  static const double fontSizeXXXL = 32.0;

  // Font Weights
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}

// App Spacing
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
}

// App Border Radius
class AppBorderRadius {
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static const double xxl = 24.0;
  static const double round = 50.0;
}

// App Shadows
class AppShadows {
  static const List<BoxShadow> small = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> medium = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> large = [
    BoxShadow(color: Color(0x24000000), blurRadius: 16, offset: Offset(0, 8)),
  ];
}

// App Constants
class AppConstants {
  // App Info
  static const String appName = 'Salla';
  static const String appVersion = '1.0.0';

  // API Constants
  static const String baseUrl = 'https://api.salla.com';
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image Quality
  static const int imageQuality = 85;
  static const int thumbnailQuality = 70;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Validation
  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;
  static const int maxEmailLength = 100;
  static const int maxPhoneLength = 15;
}

// App Routes
class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String shop = '/shop';
  static const String productDetail = '/product-detail';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String profile = '/profile';
  static const String orders = '/orders';
  static const String notifications = '/notifications';
  static const String flashSale = '/flash-sale';
  static const String live = '/live';
}

// App Images
class AppImages {
  static const String logo = 'assets/images/logo.png';
  static const String splashBackground = 'assets/images/splash_bg.png';
  static const String onboarding1 = 'assets/images/onboarding1.png';
  static const String onboarding2 = 'assets/images/onboarding2.png';
  static const String onboarding3 = 'assets/images/onboarding3.png';
  static const String placeholder = 'assets/images/placeholder.png';
  static const String noImage = 'assets/images/no_image.png';
}

// App Icons
class AppIcons {
  static const String home = 'assets/icons/home.svg';
  static const String shop = 'assets/icons/shop.svg';
  static const String cart = 'assets/icons/cart.svg';
  static const String profile = 'assets/icons/profile.svg';
  static const String search = 'assets/icons/search.svg';
  static const String filter = 'assets/icons/filter.svg';
  static const String heart = 'assets/icons/heart.svg';
  static const String heartFilled = 'assets/icons/heart_filled.svg';
  static const String star = 'assets/icons/star.svg';
  static const String starFilled = 'assets/icons/star_filled.svg';
  static const String notification = 'assets/icons/notification.svg';
  static const String menu = 'assets/icons/menu.svg';
  static const String close = 'assets/icons/close.svg';
  static const String back = 'assets/icons/back.svg';
  static const String forward = 'assets/icons/forward.svg';
  static const String camera = 'assets/icons/camera.svg';
  static const String gallery = 'assets/icons/gallery.svg';
}

// App Animations
class AppAnimations {
  static const String loading = 'assets/animations/loading.json';
  static const String success = 'assets/animations/success.json';
  static const String error = 'assets/animations/error.json';
  static const String empty = 'assets/animations/empty.json';
  static const String cart = 'assets/animations/cart.json';
}
