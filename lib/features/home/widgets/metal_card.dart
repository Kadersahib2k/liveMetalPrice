import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/metal_price.dart';
import '../../../routes/app_routes.dart';

/// A premium, glassmorphic card displaying featured spot prices for the home screen dashboard.
class MetalCard extends StatelessWidget {
  /// Metal price payload details.
  final MetalPrice metal;

  /// Constructor
  const MetalCard({
    super.key,
    required this.metal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isUp = metal.change >= 0;
    
    // Format currency display (e.g., $2,335.50)
    final formatCurrency = NumberFormat.currency(
      symbol: metal.currency == 'USD' ? '\$' : '${metal.currency} ',
      decimalDigits: metal.price > 100 ? 2 : 4,
    );

    // Dynamic gradient based on metal type
    final Color metalPrimaryColor = AppColors.getMetalColor(metal.symbol);
    
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.details,
        arguments: metal,
      ),
      child: Container(
        width: 260,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppColors.darkCard,
                    AppColors.darkCard.withValues(alpha: 0.8),
                    metalPrimaryColor.withValues(alpha: 0.15),
                  ]
                : [
                    Colors.white,
                    Colors.white.withValues(alpha: 0.9),
                    metalPrimaryColor.withValues(alpha: 0.08),
                  ],
          ),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder.withValues(alpha: 0.5)
                : AppColors.lightBorder,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: metalPrimaryColor.withValues(alpha: isDark ? 0.05 : 0.03),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Decorative background blur indicator
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: metalPrimaryColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top header block
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              metal.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${metal.symbol} / ${metal.unit}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        // Metal Badge Circle
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: metalPrimaryColor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.all(3.0),
                                child: Text(
                                  metal.symbol.substring(1), // e.g. AU from XAU
                                  style: TextStyle(
                                    color: metalPrimaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Price block
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatCurrency.format(metal.price),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Change Percent badge
                        Row(
                          children: [
                            Icon(
                              isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                              size: 16,
                              color: isUp ? AppColors.trendUp : AppColors.trendDown,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${isUp ? '+' : ''}${metal.changePercent.toStringAsFixed(2)}%',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: isUp ? AppColors.trendUp : AppColors.trendDown,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '(${isUp ? '+' : ''}${formatCurrency.format(metal.change)})',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 11,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
