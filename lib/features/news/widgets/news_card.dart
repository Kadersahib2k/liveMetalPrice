import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/news_article.dart';
import '../../../core/localization/app_localizations.dart';

/// A card widget displaying a summary of a news article with premium visual styling and localization.
class NewsCard extends StatelessWidget {
  final NewsArticle article;
  final String language;
  final VoidCallback onTap;

  const NewsCard({
    super.key,
    required this.article,
    required this.language,
    required this.onTap,
  });

  Color _getCategoryColor(String category, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    switch (category.toLowerCase()) {
      case 'commodities':
        return AppColors.gold;
      case 'markets':
        return isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
      case 'economy':
        return AppColors.trendUp;
      default:
        return AppColors.trendNeutral;
    }
  }

  String _formatRelativeTime(DateTime dateTime, String lang) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.isNegative || difference.inSeconds < 60) {
      return lang == 'hi'
          ? 'अभी-अभी'
          : lang == 'ta'
              ? 'இப்போது'
              : lang == 'ml'
                  ? 'ഇപ്പോൾ'
                  : 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}${lang == 'hi' ? ' मिनट पहले' : lang == 'ta' ? ' நிமிடத்திற்கு முன்' : lang == 'ml' ? ' മിനിറ്റ് മുൻപ്' : 'm ago'}';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}${lang == 'hi' ? ' घंटे पहले' : lang == 'ta' ? ' மணிநேரத்திற்கு முன்' : lang == 'ml' ? ' മണിക്കൂർ മുൻപ്' : 'h ago'}';
    } else {
      return '${difference.inDays}${lang == 'hi' ? ' दिन पहले' : lang == 'ta' ? ' நாட்களுக்கு முன்' : lang == 'ml' ? ' ദിവസം മുൻപ്' : 'd ago'}';
    }
  }

  String _formatReadTime(String readTime, String lang) {
    return readTime.replaceAll(
      'min read',
      lang == 'hi'
          ? 'मिनट पढ़ाई'
          : lang == 'ta'
              ? 'நிமிட வாசிப்பு'
              : lang == 'ml'
                  ? 'മിനിറ്റ് വായന'
                  : 'min read',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final catColor = _getCategoryColor(article.category, theme);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Metadata Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: catColor.withValues(alpha: 0.3), width: 0.5),
                        ),
                        child: Text(
                          AppLocalizations.translate(article.category.toLowerCase(), language).toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: catColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      if (article.isTrending) ...[
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.whatshot_rounded,
                              color: AppColors.trendDown,
                              size: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              AppLocalizations.translate('trending', language).toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.trendDown,
                                fontWeight: FontWeight.bold,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  Text(
                    _formatReadTime(article.readTime, language),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                article.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),

              // Summary Preview
              Text(
                article.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  height: 1.4,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Footer Row: Source and Elapsed Time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    article.source,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? theme.colorScheme.primary : AppColors.lightPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatRelativeTime(article.publishedAt, language),
                        style: theme.textTheme.bodySmall?.copyWith(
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
      ),
    );
  }
}
