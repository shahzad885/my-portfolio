class Blog {
  final int? id;
  final String title;
  final String category;
  final String excerpt;
  final String? content;
  final String? imageUrl;
  final DateTime? publishedAt;
  final String? author;
  final String? slug;

  Blog({
    this.id,
    required this.title,
    required this.category,
    required this.excerpt,
    this.content,
    this.imageUrl,
    this.publishedAt,
    this.author,
    this.slug,
  });

  factory Blog.fromMap(Map<String, dynamic> map) {
    return Blog(
      id: map['id'] as int?,
      title: map['title'] ?? '',
      category: map['category'] ?? 'General',
      excerpt: map['excerpt'] ?? '',
      content: map['content'],
      imageUrl: map['image_url'],
      publishedAt: map['published_at'] != null ? DateTime.tryParse(map['published_at']) : null,
      author: map['author'],
      slug: map['slug'],
    );
  }

  Map<String, dynamic> toInsert() {
    return {
      'title': title,
      'category': category,
      'excerpt': excerpt,
      'content': content,
      'image_url': imageUrl,
      'author': author,
      'slug': slug,
      // published_at default handled in DB
    }..removeWhere((key, value) => value == null);
  }
}