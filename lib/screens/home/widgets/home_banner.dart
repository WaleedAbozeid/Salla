import 'package:flutter/material.dart';
import 'package:salla/constants/app_constants.dart';

class HomeBanner extends StatelessWidget {
  const HomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      margin: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBorderRadius.lg),
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppShadows.medium,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Special Offer',
              style: TextStyle(
                fontSize: AppTypography.fontSizeSM,
                color: AppColors.white,
                fontWeight: AppTypography.medium,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Up to 50% Off',
              style: TextStyle(
                fontSize: AppTypography.fontSizeXXL,
                color: AppColors.white,
                fontWeight: AppTypography.bold,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'On selected items',
              style: TextStyle(
                fontSize: AppTypography.fontSizeMD,
                color: AppColors.white.withOpacity(0.9),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
              ),
              child: Text('Shop Now'),
            ),
          ],
        ),
      ),
    );
  }
}
