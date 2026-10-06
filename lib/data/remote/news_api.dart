import 'package:dio/dio.dart';
import '../../core/config.dart';
import '../models/article.dart';

class NewsApi {
  NewsApi(this._dio);

  final Dio _dio;

  Future<({List<Article> articles, int total})> fetch({
    required String query,
    required int page,
  }) async {
    final isSearch = query.trim().isNotEmpty;
    final params = <String, dynamic>{
      'page': page,
      'pageSize': Config.pageSize,
    };
    if (isSearch) {
      params['q'] = query.trim();
      params['sortBy'] = 'publishedAt';
      params['language'] = 'en';
    } else {
      params['country'] = 'us';
    }

    final response = await _dio.get(
      isSearch ? 'everything' : 'top-headlines',
      queryParameters: params,
    );

    final data = response.data as Map<String, dynamic>;
    final articles = (data['articles'] as List)
        .map((e) => Article.fromJson(e as Map<String, dynamic>))
        .where((a) => a.title != '[Removed]')
        .toList();

    return (articles: articles, total: data['totalResults'] as int);
  }
}