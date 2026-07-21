import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_error_widget.dart';
import '../../../core/widgets/skeleton_loading.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/price_alert.dart';
import '../../../providers/providers.dart';
import '../../../providers/news_provider.dart';
import '../../../routes/app_routes.dart';
import '../../../core/localization/app_localizations.dart';
import '../../news/presentation/news_screen.dart';
import '../../portfolio/presentation/portfolio_screen.dart';
import '../../alerts/presentation/alerts_screen.dart';
import '../../calculator/presentation/calculator_screen.dart';
import '../widgets/metal_card.dart';
import '../widgets/price_tile.dart';
import '../../../core/widgets/fade_slide_in.dart';

/// The main dashboard screen showing live prices, featured sliders, filtering tabs, and market indicators.
class HomeScreen extends ConsumerStatefulWidget {
  /// Constructor
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentTab = 0;
  // Current active filter category: 'All', 'Precious', 'Base', 'Favorites'
  String _activeCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch providers
    final pricesAsync = ref.watch(metalPricesProvider);
    final favorites = ref.watch(favoritesProvider);
    final settings = ref.watch(settingsProvider);

    // Listen for triggered price alerts globally
    ref.listen<PriceAlert?>(triggeredAlertProvider, (previous, next) {
      if (next != null) {
        final format = NumberFormat.currency(
          symbol: settings.currency == 'USD' ? '\$' : '${settings.currency} ',
          decimalDigits: 2,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${AppLocalizations.translate('price_alert_triggered', settings.language)} ${next.symbol} reached ${format.format(next.targetPrice)}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.trendDown,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
        // Clear triggered state
        ref.read(triggeredAlertProvider.notifier).state = null;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _currentTab == 0
                    ? Icons.analytics_rounded
                    : _currentTab == 1
                    ? Icons.newspaper_rounded
                    : _currentTab == 2
                    ? Icons.wallet_rounded
                    : _currentTab == 3
                    ? Icons.notifications_active_rounded
                    : Icons.calculate_rounded,
                color: theme.colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _currentTab == 0
                      ? AppLocalizations.translate(
                          'app_title',
                          settings.language,
                        )
                      : _currentTab == 1
                      ? AppLocalizations.translate(
                          'india_market_news',
                          settings.language,
                        )
                      : _currentTab == 2
                      ? AppLocalizations.translate(
                          'portfolio',
                          settings.language,
                        )
                      : _currentTab == 3
                      ? AppLocalizations.translate('alerts', settings.language)
                      : AppLocalizations.translate(
                          'calculator',
                          settings.language,
                        ),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                _LiveClockText(isDark: isDark),
              ],
            ),
          ],
        ),
        actions: [
          // Search Icon Button
          if (_currentTab == 0)
            IconButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
              icon: const Icon(Icons.search_rounded),
              tooltip: AppLocalizations.translate(
                'search_metals',
                settings.language,
              ),
            ),
          // Refresh Button
          if (_currentTab == 0 || _currentTab == 1)
            IconButton(
              onPressed: () {
                if (_currentTab == 0) {
                  ref.read(metalPricesProvider.notifier).fetchPrices();
                } else {
                  ref.read(newsArticlesProvider.notifier).refreshNews();
                }
              },
              icon: const Icon(Icons.refresh_rounded),
              tooltip: _currentTab == 0
                  ? AppLocalizations.translate(
                      'refresh_prices',
                      settings.language,
                    )
                  : AppLocalizations.translate(
                      'refresh_news',
                      settings.language,
                    ),
            ),
          // Settings Button
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings_rounded),
            tooltip: AppLocalizations.translate(
              'app_settings',
              settings.language,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _currentTab,
        children: [
          _buildMarketsTab(theme, isDark, pricesAsync, favorites, settings),
          const NewsScreen(),
          const PortfolioScreen(),
          const AlertsScreen(),
          const CalculatorScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 0.8,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (index) {
            setState(() {
              _currentTab = index;
            });
          },
          backgroundColor: isDark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: isDark
              ? AppColors.darkTextSecondary
              : AppColors.lightTextSecondary,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.trending_up_rounded),
              label: AppLocalizations.translate('markets', settings.language),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.newspaper_outlined),
              activeIcon: const Icon(Icons.newspaper_rounded),
              label: AppLocalizations.translate('news', settings.language),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.wallet_outlined),
              activeIcon: const Icon(Icons.wallet_rounded),
              label: AppLocalizations.translate('portfolio', settings.language),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.notifications_none_rounded),
              activeIcon: const Icon(Icons.notifications_active_rounded),
              label: AppLocalizations.translate('alerts', settings.language),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calculate_outlined),
              activeIcon: const Icon(Icons.calculate_rounded),
              label: AppLocalizations.translate(
                'calculator',
                settings.language,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketsTab(
    ThemeData theme,
    bool isDark,
    AsyncValue<List<dynamic>> pricesAsync,
    List<String> favorites,
    dynamic settings,
  ) {
    return RefreshIndicator(
      onRefresh: () => ref.read(metalPricesProvider.notifier).fetchPrices(),
      child: pricesAsync.when(
        loading: () => SkeletonLoading.metalListSkeleton(context),
        error: (error, _) => CustomErrorWidget(
          title: AppLocalizations.translate(
            'request_failed',
            settings.language,
          ),
          message: error.toString(),
          error: error,
          onRetry: () => ref.read(metalPricesProvider.notifier).fetchPrices(),
        ),
        data: (metalPrices) {
          final filteredMetals = metalPrices.where((metal) {
            if (_activeCategory == 'Precious') {
              return metal.category == 'Precious';
            } else if (_activeCategory == 'Base') {
              return metal.category == 'Base';
            } else if (_activeCategory == 'Favorites') {
              return favorites.contains(metal.symbol.toUpperCase());
            }
            return true;
          }).toList();

          final featuredMetals = metalPrices
              .where(
                (m) =>
                    m.symbol == 'XAU' || m.symbol == 'XAG' || m.symbol == 'XPT',
              )
              .toList();

          final screenWidth = MediaQuery.of(context).size.width;
          final isWideScreen = screenWidth > 720;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    AppLocalizations.translate(
                      'featured_assets',
                      settings.language,
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                SizedBox(
                  height: 166,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 16, right: 16),
                    itemCount: featuredMetals.length,
                    itemBuilder: (context, index) {
                      return FadeSlideIn(
                        delay: Duration(milliseconds: index * 60),
                        child: MetalCard(metal: featuredMetals[index]),
                      );
                    },
                  ),
                ),

                if (settings.currency == 'INR') ...[
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCard.withValues(alpha: 0.4)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder.withValues(alpha: 0.3)
                              : AppColors.lightBorder,
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<Map<String, dynamic>>(
                                  value: ref.watch(selectedStateProvider),
                                  isExpanded: true,
                                  dropdownColor: isDark
                                      ? AppColors.darkSurface
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  icon: const Icon(
                                    Icons.arrow_drop_down_rounded,
                                  ),
                                  items: AppConstants.indianStates.map((state) {
                                    final markupPercent =
                                        (state['markup'] - 1.0) * 100;
                                    final markupText = markupPercent == 0
                                        ? 'Base Price'
                                        : '+${markupPercent.toStringAsFixed(1)}%';
                                    return DropdownMenuItem<
                                      Map<String, dynamic>
                                    >(
                                      value: state,
                                      child: Text(
                                        '${state['name']} ($markupText)',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      ref
                                              .read(
                                                selectedStateProvider.notifier,
                                              )
                                              .state =
                                          val;
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        settings.currency == 'INR'
                            ? AppLocalizations.translate(
                                'india_markets',
                                settings.language,
                              )
                            : AppLocalizations.translate(
                                'market_prices',
                                settings.language,
                              ),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (metalPrices.isNotEmpty)
                        Text(
                          '${AppLocalizations.translate('updated', settings.language)} ${DateFormat('HH:mm:ss').format(metalPrices.first.lastUpdated)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Precious', 'Base', 'Favorites'].map((
                        category,
                      ) {
                        final isSelected = _activeCategory == category;
                        final displayLabel = AppLocalizations.translate(
                          category.toLowerCase(),
                          settings.language,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                            label: Text(
                              displayLabel,
                              overflow: TextOverflow.visible,
                              softWrap: false,
                            ),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                _activeCategory = category;
                              });
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.transparent
                                  : (isDark
                                        ? AppColors.darkBorder
                                        : AppColors.lightBorder),
                            ),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                if (filteredMetals.isEmpty)
                  EmptyWidget(
                    title: _activeCategory == 'Favorites'
                        ? AppLocalizations.translate(
                            'no_favorites',
                            settings.language,
                          )
                        : AppLocalizations.translate(
                            'no_assets',
                            settings.language,
                          ),
                    message: _activeCategory == 'Favorites'
                        ? AppLocalizations.translate(
                            'tap_star_desc',
                            settings.language,
                          )
                        : AppLocalizations.translate(
                            'adjust_search_desc',
                            settings.language,
                          ),
                    icon: _activeCategory == 'Favorites'
                        ? Icons.star_outline_rounded
                        : Icons.search_rounded,
                  )
                else if (isWideScreen)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 12,
                            childAspectRatio: 3.2,
                          ),
                      itemCount: filteredMetals.length,
                      itemBuilder: (context, index) {
                        return FadeSlideIn(
                          delay: Duration(milliseconds: index * 40),
                          child: PriceTile(metal: filteredMetals[index]),
                        );
                      },
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: filteredMetals.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return FadeSlideIn(
                        delay: Duration(milliseconds: index * 40),
                        child: PriceTile(metal: filteredMetals[index]),
                      );
                    },
                  ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LiveClockText extends StatefulWidget {
  final bool isDark;
  const _LiveClockText({required this.isDark});

  @override
  State<_LiveClockText> createState() => _LiveClockTextState();
}

class _LiveClockTextState extends State<_LiveClockText> {
  late DateTime _time;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _time = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _time = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      DateFormat('EEE, d MMM • hh:mm:ss a').format(_time),
      style: theme.textTheme.bodySmall?.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: widget.isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary,
      ),
    );
  }
}
