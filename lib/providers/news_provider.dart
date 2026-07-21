import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/news_api_service.dart';
import '../models/news_article.dart';
import '../repository/news_repository.dart';
import '../repository/news_repository_impl.dart';
import 'connectivity_provider.dart';
import 'providers.dart';

/// Exposes the news API service instance.
final newsApiServiceProvider = Provider<NewsApiService>((ref) {
  return NewsApiServiceImpl();
});

/// Exposes the news repository instance.
final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  final apiService = ref.watch(newsApiServiceProvider);
  return NewsRepositoryImpl(apiService);
});

/// StateNotifier that manages live-updating news feed.
class NewsArticlesNotifier extends StateNotifier<AsyncValue<List<NewsArticle>>> {
  final NewsRepository _repository;
  final Ref _ref;
  Timer? _pollingTimer;

  NewsArticlesNotifier(this._repository, this._ref) : super(const AsyncLoading()) {
    fetchInitialNews();
    _startLiveNewsUpdates();

    // Listen for language updates to automatically reload localized articles
    _ref.listen(settingsProvider, (previous, next) {
      if (previous?.language != next.language) {
        fetchInitialNews();
      }
    });
  }

  /// Fetches initial news seed items in the active language.
  Future<void> fetchInitialNews() async {
    final language = _ref.read(settingsProvider).language;
    final prefs = _ref.read(sharedPreferencesProvider);
    final cacheKey = 'cached_news_$language';

    try {
      state = const AsyncLoading<List<NewsArticle>>().copyWithPrevious(state);
      
      final isOnline = _ref.read(connectivityProvider);
      if (!isOnline) {
        throw Exception('Device is offline');
      }

      final news = await _repository.getNewsArticles(language);
      
      // Save to cache
      final newsJson = jsonEncode(news.map((a) => a.toJson()).toList());
      await prefs.setString(cacheKey, newsJson);

      state = AsyncData(news);
    } catch (e, st) {
      final cachedJson = prefs.getString(cacheKey);
      if (cachedJson != null) {
        try {
          final List<dynamic> decoded = jsonDecode(cachedJson);
          final cachedNews = decoded.map((json) => NewsArticle.fromJson(json)).toList();
          state = AsyncData(cachedNews);
          return;
        } catch (_) {}
      }
      state = AsyncError(e, st);
    }
  }

  /// Refreshes the news feed on pull-to-refresh.
  Future<void> refreshNews() async {
    await fetchInitialNews();
  }

  /// Periodically fetches a new simulated breaking news story to prepend to the list,
  /// representing live feed updates.
  void _startLiveNewsUpdates() {
    _pollingTimer?.cancel();
    // Simulate a new news article coming in every 45 seconds
    _pollingTimer = Timer.periodic(const Duration(seconds: 45), (timer) async {
      final isOnline = _ref.read(connectivityProvider);
      if (!isOnline) return; // Skip if offline

      if (state.hasValue) {
        final currentArticles = state.value ?? [];
        final language = _ref.read(settingsProvider).language;
        final newArticle = await _repository.fetchLatestBreakingNews(language);
        if (newArticle != null) {
          // Prepend new article to the list to show live update at the top
          final updated = [newArticle, ...currentArticles];
          state = AsyncData(updated);

          // Save updated list to cache
          final prefs = _ref.read(sharedPreferencesProvider);
          final cacheKey = 'cached_news_$language';
          final newsJson = jsonEncode(updated.map((a) => a.toJson()).toList());
          await prefs.setString(cacheKey, newsJson);
        }
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}

/// Provider exposing the live news articles list.
final newsArticlesProvider = StateNotifierProvider<NewsArticlesNotifier, AsyncValue<List<NewsArticle>>>((ref) {
  final repo = ref.watch(newsRepositoryProvider);
  return NewsArticlesNotifier(repo, ref);
});

/// Provider for trending/breaking news (used for top ticker).
final breakingNewsProvider = Provider<List<NewsArticle>>((ref) {
  final newsAsync = ref.watch(newsArticlesProvider);
  return newsAsync.when(
    data: (articles) => articles.where((a) => a.isTrending).toList(),
    error: (_, __) => [],
    loading: () => [],
  );
});
