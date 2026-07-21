import '../api/news_api_service.dart';
import '../models/news_article.dart';
import 'news_repository.dart';

/// Implementation of [NewsRepository] utilizing [NewsApiService].
class NewsRepositoryImpl implements NewsRepository {
  final NewsApiService _newsApiService;

  /// Constructor
  NewsRepositoryImpl(this._newsApiService);

  @override
  Future<List<NewsArticle>> getNewsArticles(String language) {
    return _newsApiService.fetchNewsArticles(language);
  }

  @override
  Future<NewsArticle?> fetchLatestBreakingNews(String language) async {
    try {
      return await _newsApiService.fetchLatestBreakingNews(language);
    } catch (_) {
      return null;
    }
  }
}
