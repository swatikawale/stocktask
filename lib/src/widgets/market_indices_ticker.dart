import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';

class MarketIndicesTicker extends StatelessWidget {
  const MarketIndicesTicker({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final cardBorder =
        isDark ? AppColors.darkCardBorder.withOpacity(0.6) : AppColors.lightCardBorder;
    final primaryText = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryText = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return SizedBox(
      height: 72, // enough room for 2 rows with padding
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: AppConstants.mockIndices.length,
        itemBuilder: (context, index) {
          final item = AppConstants.mockIndices[index];
          final isUp = item['isUp'] as bool;
          final accentColor = isUp ? AppColors.gainGreen : AppColors.lossRed;

          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 10, top: 2, bottom: 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardBorder),
            ),
            // Use a simple Column with mainAxisSize.min — no spaceBetween
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: symbol + trend icon
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['symbol'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          color: secondaryText,
                        ),
                      ),
                    ),
                    Icon(
                      isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      size: 14,
                      color: accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Row 2: value + % badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['value'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        item['pct'] as String,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
