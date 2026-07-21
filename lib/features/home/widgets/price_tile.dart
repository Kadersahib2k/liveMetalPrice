import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/metal_price.dart';
import '../../../providers/providers.dart';
import '../../../routes/app_routes.dart';

/// A reusable compact price tile component showing price details and a quick favorite trigger.
class PriceTile extends ConsumerWidget {
  /// Metal price details.
  final MetalPrice metal;

  /// Constructor
  const PriceTile({
    super.key,
    required this.metal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isUp = metal.change >= 0;
    
    // Check if favorited in State
    final favorites = ref.watch(favoritesProvider);
    final isFav = favorites.contains(metal.symbol.toUpperCase());

    // Format currency display
    final formatCurrency = NumberFormat.currency(
      symbol: metal.currency == 'USD' ? '\$' : '${metal.currency} ',
      decimalDigits: metal.price > 100 ? 2 : 4,
    );

    final metalPrimaryColor = AppColors.getMetalColor(metal.symbol);

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.details,
        arguments: metal,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard.withValues(alpha: 0.4) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkBorder.withValues(alpha: 0.3) : AppColors.lightBorder,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Metal icon block
            Container(
              width: 50,
              height: 44,
              decoration: BoxDecoration(
                color: metalPrimaryColor.withValues(alpha: isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Text(
                      metal.symbol,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: metalPrimaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Name and Symbol block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metal.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Per ${metal.unit}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Price & Trend badge block
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatCurrency.format(metal.price),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                // Trend badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isUp ? AppColors.trendUp : AppColors.trendDown).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isUp ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
                        size: 16,
                        color: isUp ? AppColors.trendUp : AppColors.trendDown,
                      ),
                      Text(
                        '${isUp ? '+' : ''}${metal.changePercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: isUp ? AppColors.trendUp : AppColors.trendDown,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            // Favorites Quick Toggle Button
            IconButton(
              onPressed: () {
                ref.read(favoritesProvider.notifier).toggleFavorite(metal.symbol);
              },
              icon: Icon(
                isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                color: isFav ? AppColors.gold : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                size: 24,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
