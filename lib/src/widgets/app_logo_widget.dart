import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';

class AppLogoWidget extends StatelessWidget {
  final double size;
  final bool showText;
  final bool showTagline;

  const AppLogoWidget({
    super.key,
    this.size = 40.0,
    this.showText = false,
    this.showTagline = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoImage = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.25),
          gradient: const LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Image.asset(
          AppConstants.logoAssetPath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.candlestick_chart_rounded,
                size: size * 0.6,
                color: AppColors.gainGreen,
              ),
            );
          },
        ),
      ),
    );

    if (!showText) return logoImage;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        logoImage,
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      fontSize: size * 0.48,
                    ),
                children: const [
                  TextSpan(
                    text: 'Stock',
                    style: TextStyle(color: AppColors.primaryBlue),
                  ),
                  TextSpan(
                    text: 'Task',
                    style: TextStyle(color: AppColors.gainGreen),
                  ),
                ],
              ),
            ),
            if (showTagline)
              Text(
                AppConstants.appTagline,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.darkTextSecondary,
                      fontSize: 11,
                    ),
              ),
          ],
        ),
      ],
    );
  }
}
