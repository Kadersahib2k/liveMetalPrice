import '../models/news_article.dart';

/// Repository contract managing retrieval of news articles and live updates.
abstract class NewsRepository {
  /// Fetches a list of all current news articles in the selected [language].
  Future<List<NewsArticle>> getNewsArticles(String language);

  /// Fetches the latest live breaking news item in the selected [language].
  Future<NewsArticle?> fetchLatestBreakingNews(String language);
}
