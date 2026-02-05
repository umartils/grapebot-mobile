class Article {
  final String id;
  final String title;
  final String summary;
  final String category;
  final String fullContent;
  final String imageUrl;

  Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.fullContent,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'category': category,
      'fullContent': fullContent,
      'imageUrl': imageUrl,
    };
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      title: json['title'],
      summary: json['summary'],
      category: json['category'],
      fullContent: json['fullContent'],
      imageUrl: json['imageUrl'],
    );
  }
}
