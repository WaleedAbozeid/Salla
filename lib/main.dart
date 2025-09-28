import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:salla/firebase_options.dart';
import 'package:salla/constants/app_constants.dart';
import 'package:salla/providers/auth_provider.dart';
import 'package:salla/providers/cart_provider.dart';
import 'package:salla/providers/product_provider.dart';
import 'package:salla/providers/order_provider.dart';
import 'package:salla/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
        ChangeNotifierProvider(create: (context) => ProductProvider()),
        ChangeNotifierProvider(create: (context) => OrderProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          fontFamily: AppTypography.fontFamily,
          textTheme: TextTheme(
            displayLarge: TextStyle(
              fontSize: AppTypography.fontSizeXXXL,
              fontWeight: AppTypography.bold,
              color: AppColors.textPrimary,
            ),
            displayMedium: TextStyle(
              fontSize: AppTypography.fontSizeXXL,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
            displaySmall: TextStyle(
              fontSize: AppTypography.fontSizeXL,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
            headlineMedium: TextStyle(
              fontSize: AppTypography.fontSizeLG,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
            titleLarge: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              fontWeight: AppTypography.medium,
              color: AppColors.textPrimary,
            ),
            bodyLarge: TextStyle(
              fontSize: AppTypography.fontSizeMD,
              fontWeight: AppTypography.regular,
              color: AppColors.textPrimary,
            ),
            bodyMedium: TextStyle(
              fontSize: AppTypography.fontSizeSM,
              fontWeight: AppTypography.regular,
              color: AppColors.textSecondary,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
              ),
              textStyle: TextStyle(
                fontSize: AppTypography.fontSizeMD,
                fontWeight: AppTypography.medium,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              borderSide: BorderSide(color: AppColors.mediumGray),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              borderSide: BorderSide(color: AppColors.mediumGray),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              borderSide: BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              borderSide: BorderSide(color: AppColors.error),
            ),
            contentPadding: EdgeInsets.all(AppSpacing.md),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: AppColors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            shadowColor: AppColors.lightGray,
            titleTextStyle: TextStyle(
              fontSize: AppTypography.fontSizeLG,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            backgroundColor: AppColors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textSecondary,
            type: BottomNavigationBarType.fixed,
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
