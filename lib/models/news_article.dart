import 'package:equatable/equatable.dart';

/// Model representing a news article, focusing on Indian commodities and markets.
class NewsArticle extends Equatable {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String source;
  final String category;
  final DateTime publishedAt;
  final String readTime;
  final bool isTrending;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.source,
    required this.category,
    required this.publishedAt,
    required this.readTime,
    this.isTrending = false,
  });

  NewsArticle copyWith({
    String? id,
    String? title,
    String? summary,
    String? content,
    String? source,
    String? category,
    DateTime? publishedAt,
    String? readTime,
    bool? isTrending,
  }) {
    return NewsArticle(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      source: source ?? this.source,
      category: category ?? this.category,
      publishedAt: publishedAt ?? this.publishedAt,
      readTime: readTime ?? this.readTime,
      isTrending: isTrending ?? this.isTrending,
    );
  }

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      content: json['content'] as String,
      source: json['source'] as String,
      category: json['category'] as String,
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      readTime: json['readTime'] as String,
      isTrending: json['isTrending'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'content': content,
      'source': source,
      'category': category,
      'publishedAt': publishedAt.toIso8601String(),
      'readTime': readTime,
      'isTrending': isTrending,
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        summary,
        content,
        source,
        category,
        publishedAt,
        readTime,
        isTrending,
      ];
}
