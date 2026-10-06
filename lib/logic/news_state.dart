import 'package:freezed_annotation/freezed_annotation.dart';
import '../data/models/article.dart';

part 'news_state.freezed.dart';

enum NewsStatus { initial, loading, success, failure }

@freezed
abstract class NewsState with _$NewsState {
  const factory NewsState({
    @Default(NewsStatus.initial) NewsStatus status,
    @Default(<Article>[]) List<Article> articles,
    @Default('') String query,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(false) bool fromCache,
    @Default(false) bool loadingMore,
    String? error,
  }) = _NewsState;
}