import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/models/article.dart';
import 'news_page.dart';

class ArticlePage extends StatelessWidget {
  const ArticlePage({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final image = article.urlToImage;

    return Scaffold(
      appBar: AppBar(title: Text(article.source.name ?? 'Article')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 16),
          Text(article.title ?? '', style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            [
              if (article.author != null) article.author!,
              formatDate(article.publishedAt),
            ].join('  •  '),
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          if (article.description != null)
            Text(article.description!, style: textTheme.bodyLarge),
          if (article.content != null) ...[
            const SizedBox(height: 12),
            Text(article.content!, style: textTheme.bodyMedium),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(article.url),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Read full article'),
          ),
        ],
      ),
    );
  }
}