import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/config.dart';
import 'core/router.dart';
import 'data/local/news_cache.dart';
import 'data/news_repository.dart';
import 'data/remote/news_api.dart';
import 'logic/news_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final dio = Dio(
    BaseOptions(
      baseUrl: Config.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'X-Api-Key': Config.newsApiKey},
    ),
  );

  final repository = NewsRepository(NewsApi(dio), NewsCache());
  runApp(NewsApp(repository: repository));
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key, required this.repository});

  final NewsRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NewsCubit(repository),
      child: MaterialApp.router(
        title: 'News Reader',
        routerConfig: router,
        themeMode: ThemeMode.system,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
    );
  }
}