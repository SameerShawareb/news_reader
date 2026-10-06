import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/article.dart';

class NewsCache {
  Database? _db;

  Future<Database> get _database async {
    return _db ??= await openDatabase(
      join(await getDatabasesPath(), 'news_cache.db'),
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE articles (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          query TEXT NOT NULL,
          url TEXT NOT NULL,
          json TEXT NOT NULL,
          UNIQUE(query, url)
        )
      '''),
    );
  }

  Future<void> replace(String query, List<Article> articles) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('articles', where: 'query = ?', whereArgs: [query]);
      final batch = txn.batch();
      for (final a in articles) {
        batch.insert(
          'articles',
          {'query': query, 'url': a.url, 'json': jsonEncode(a.toJson())},
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> append(String query, List<Article> articles) async {
    final db = await _database;
    final batch = db.batch();
    for (final a in articles) {
      batch.insert(
        'articles',
        {'query': query, 'url': a.url, 'json': jsonEncode(a.toJson())},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Article>> read(String query) async {
    final db = await _database;
    final rows = await db.query(
      'articles',
      where: 'query = ?',
      whereArgs: [query],
      orderBy: 'id ASC',
    );
    return rows
        .map((r) => Article.fromJson(
        jsonDecode(r['json'] as String) as Map<String, dynamic>))
        .toList();
  }
}