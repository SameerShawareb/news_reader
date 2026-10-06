import 'package:go_router/go_router.dart';
import '../data/models/article.dart';
import '../ui/article_page.dart';
import '../ui/news_page.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const NewsPage(),
      routes: [
        GoRoute(
          path: 'article',
          builder: (context, state) =>
              ArticlePage(article: state.extra as Article),
        ),
      ],
    ),
  ],
);