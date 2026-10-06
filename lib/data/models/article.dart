import 'package:freezed_annotation/freezed_annotation.dart';

part 'article.freezed.dart';
part 'article.g.dart';

@freezed
abstract class ArticleSource with _$ArticleSource {
  const factory ArticleSource({String? id, String? name}) = _ArticleSource;

  factory ArticleSource.fromJson(Map<String, dynamic> json) =>
      _$ArticleSourceFromJson(json);
}

@freezed
abstract class Article with _$Article {
  @JsonSerializable(explicitToJson: true)
  const factory Article({
    @Default(ArticleSource()) ArticleSource source,
    String? author,
    String? title,
    String? description,
    required String url,
    String? urlToImage,
    String? publishedAt,
    String? content,
  }) = _Article;

  factory Article.fromJson(Map<String, dynamic> json) =>
      _$ArticleFromJson(json);
}