import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/news_repository.dart';
import 'news_state.dart';

class NewsCubit extends Cubit<NewsState> {
  NewsCubit(this._repository) : super(const NewsState());

  final NewsRepository _repository;
  int _requestId = 0;

  Future<void> load({String? query}) async {
    final q = query ?? state.query;
    final id = ++_requestId;
    print('load called: query="$q"');

    emit(state.copyWith(
      status: NewsStatus.loading,
      query: q,
      articles: q == state.query ? state.articles : const [],
      loadingMore: false,
      error: null,
    ));

    try {
      final result = await _repository.getNews(query: q, page: 1);
      if (id != _requestId) return;
      emit(state.copyWith(
        status: NewsStatus.success,
        articles: result.articles,
        page: 1,
        hasMore: result.hasMore,
        fromCache: result.fromCache,
        error: null,
      ));
    } on NewsException catch (e) {
      if (id != _requestId) return;
      emit(state.copyWith(status: NewsStatus.failure, error: e.message));
    }
  }
    Future<void> loadMore() async {
      print('loadMore: hasMore=${state.hasMore} loadingMore=${state.loadingMore} status=${state.status} page=${state.page}');
    if (!state.hasMore ||
        state.loadingMore ||
        state.status != NewsStatus.success) {
      return;
    }

    final id = _requestId;
    final nextPage = state.page + 1;
    emit(state.copyWith(loadingMore: true));

    try {
      final result =
      await _repository.getNews(query: state.query, page: nextPage);
      if (id != _requestId) return;
      final known = state.articles.map((a) => a.url).toSet();
      final fresh = result.articles.where((a) => !known.contains(a.url));
      emit(state.copyWith(
        articles: [...state.articles, ...fresh],
        page: nextPage,
        hasMore: result.hasMore,
        loadingMore: false,
      ));
    } on NewsException catch (e) {
      if (id != _requestId) return;
      emit(state.copyWith(loadingMore: false, error: e.message));
    }
  }
}