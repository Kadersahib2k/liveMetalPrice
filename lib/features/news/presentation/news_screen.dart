import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_error_widget.dart';
import '../../../core/widgets/skeleton_loading.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../models/news_article.dart';
import '../../../providers/news_provider.dart';
import '../../../providers/providers.dart';
import '../../../core/localization/app_localizations.dart';
import '../widgets/news_card.dart';
import '../../../core/widgets/fade_slide_in.dart';

/// Screen displaying Indian commodity, market, and economy news with live simulated updates.
class NewsScreen extends ConsumerStatefulWidget {
  /// Constructor
  const NewsScreen({super.key});

  @override
  ConsumerState<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends ConsumerState<NewsScreen> {
  String _activeCategory = 'All';
  
  // Breaking News Ticker state
  int _tickerIndex = 0;
  Timer? _tickerTimer;

  @override
  void initState() {
    super.initState();
    _startTickerTimer();
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    super.dispose();
  }

  void _startTickerTimer() {
    _tickerTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      final trending = ref.read(breakingNewsProvider);
      if (trending.isNotEmpty) {
        setState(() {
          _tickerIndex = (_tickerIndex + 1) % trending.length;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final language = settings.language;
    
    final newsAsync = ref.watch(newsArticlesProvider);
    final trendingNews = ref.watch(breakingNewsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live News Ticker (Breaking News)
        if (trendingNews.isNotEmpty)
          _buildBreakingNewsTicker(theme, trendingNews[_tickerIndex % trendingNews.length], language, trendingNews),

        // Category Filter Chips
        _buildCategoryChips(theme, language),

        // Live News List
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(newsArticlesProvider.notifier).refreshNews(),
            child: newsAsync.when(
              loading: () => SkeletonLoading.metalListSkeleton(context),
              error: (error, _) => CustomErrorWidget(
                title: AppLocalizations.translate('failed_load_news', language),
                message: error.toString(),
                error: error,
                onRetry: () => ref.read(newsArticlesProvider.notifier).refreshNews(),
              ),
              data: (articles) {
                // Apply category filtering
                final filteredArticles = articles.where((article) {
                  if (_activeCategory == 'All') return true;
                  return article.category.toLowerCase() == _activeCategory.toLowerCase();
                }).toList();

                if (filteredArticles.isEmpty) {
                  return EmptyWidget(
                    title: AppLocalizations.translate('no_news_available', language),
                    message: AppLocalizations.translate('check_back_later', language),
                    icon: Icons.article_rounded,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  itemCount: filteredArticles.length,
                  itemBuilder: (context, index) {
                    final article = filteredArticles[index];
                    return FadeSlideIn(
                      delay: Duration(milliseconds: index * 50),
                      child: NewsCard(
                        article: article,
                        language: language,
                        onTap: () => _showArticleDetails(context, filteredArticles, index, language),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBreakingNewsTicker(ThemeData theme, NewsArticle article, String language, List<NewsArticle> trendingNews) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        children: [
          // Breaking News Label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.trendDown,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                const Icon(Icons.flash_on_rounded, color: Colors.white, size: 12),
                const SizedBox(width: 2),
                Text(
                  AppLocalizations.translate('breaking', language),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Auto-sliding text
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.3),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: GestureDetector(
                key: ValueKey<String>(article.id),
                onTap: () => _showArticleDetails(context, trendingNews, _tickerIndex % trendingNews.length, language),
                child: Text(
                  article.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.trendNeutral,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Next breaking headline',
            onPressed: () {
              setState(() {
                _tickerIndex = (_tickerIndex + 1) % trendingNews.length;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(ThemeData theme, String language) {
    final categories = ['All', 'Commodities', 'Markets', 'Economy', 'General'];
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = _activeCategory == category;
          final displayLabel = AppLocalizations.translate(category.toLowerCase(), language);
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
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
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  void _showArticleDetails(BuildContext context, List<NewsArticle> articles, int initialIndex, String language) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        int currentIndex = initialIndex;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final article = articles[currentIndex];

            return Container(
              height: MediaQuery.of(context).size.height * 0.82,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Pull Handle Indicator
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 48,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Content Area
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Source + Category + Navigation Arrows Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  AppLocalizations.translate(article.category.toLowerCase(), language).toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              // Navigating arrows to cycle through current news articles
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(8),
                                    tooltip: 'Previous article',
                                    onPressed: currentIndex > 0
                                        ? () {
                                            setSheetState(() {
                                              currentIndex--;
                                            });
                                          }
                                        : null,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${currentIndex + 1} / ${articles.length}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(8),
                                    tooltip: 'Next article',
                                    onPressed: currentIndex < articles.length - 1
                                        ? () {
                                            setSheetState(() {
                                              currentIndex++;
                                            });
                                          }
                                        : null,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Title
                          Text(
                            article.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Source, Read time & Date Row
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                const Icon(Icons.newspaper_rounded, size: 16, color: AppColors.trendNeutral),
                                const SizedBox(width: 6),
                                Text(
                                  article.source,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const CircleAvatar(radius: 2, backgroundColor: AppColors.trendNeutral),
                                const SizedBox(width: 8),
                                Text(
                                  article.readTime,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const CircleAvatar(radius: 2, backgroundColor: AppColors.trendNeutral),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('dd MMM, hh:mm a').format(article.publishedAt),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Decorative Divider Line
                          Container(
                            height: 1,
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                          const SizedBox(height: 20),

                          // Body Content
                          Text(
                            article.content,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontSize: 15,
                              height: 1.6,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Sticky Action Bar
                  Container(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      bottom: MediaQuery.of(context).padding.bottom + 16,
                      top: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      border: Border(
                        top: BorderSide(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          width: 0.8,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                              foregroundColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close_rounded),
                            label: Text(AppLocalizations.translate('close', language)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final shareText = '*${article.title}*\n\n${article.summary}\n\nRead more: https://livemetalprices.com/news/${article.id}';
                              final box = context.findRenderObject() as RenderBox?;
                              final sharePositionOrigin = box != null
                                  ? box.localToGlobal(Offset.zero) & box.size
                                  : null;
                              await SharePlus.instance.share(
                                ShareParams(
                                  text: shareText,
                                  title: article.title,
                                  sharePositionOrigin: sharePositionOrigin,
                                ),
                              );
                            },
                            icon: const Icon(Icons.share_rounded),
                            label: Text(AppLocalizations.translate('share', language)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
