import 'package:dio/dio.dart';
import '../core/config.dart';
import 'local/news_cache.dart';
import 'models/article.dart';
import 'remote/news_api.dart';

class NewsException implements Exception {
  NewsException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NewsResult {
  const NewsResult({
    required this.articles,
    required this.hasMore,
    required this.fromCache,
  });

  final List<Article> articles;
  final bool hasMore;
  final bool fromCache;
}

class NewsRepository {
  NewsRepository(this._api, this._cache);

  final NewsApi _api;
  final NewsCache _cache;

  Future<NewsResult> getNews({
    required String query,
    required int page,
  }) async {
    final key = query.trim();
    try {
      final result = await _api.fetch(query: key, page: page);
      print('query="$key" page=$page total=${result.total} raw=${result.rawCount}');
      if (page == 1) {
        await _cache.replace(key, result.articles);
      } else {
        await _cache.append(key, result.articles);
      }
      final hasMore = result.rawCount == Config.pageSize &&
          page * Config.pageSize < Config.maxResults;
      return NewsResult(
        articles: result.articles,
        hasMore: hasMore,
        fromCache: false,
      );
    } on DioException catch (e) {
      if (page == 1) {
        final cached = await _cache.read(key);
        if (cached.isNotEmpty) {
          return NewsResult(
            articles: cached,
            hasMore: false,
            fromCache: true,
          );
        }
      }
      throw NewsException(_messageFor(e));
    }
  }

  String _messageFor(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request timed out.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}