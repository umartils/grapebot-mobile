import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';

class StorageService {
  static const String _articlesKey = 'articles';

  Future<List<Article>> loadArticles() async {
    final prefs = await SharedPreferences.getInstance();
    final articlesJson = prefs.getString(_articlesKey);

    if (articlesJson == null) {
      return [];
    }

    final List<dynamic> decoded = json.decode(articlesJson);
    return decoded.map((item) => Article.fromJson(item)).toList();
  }

  Future<void> saveArticles(List<Article> articles) async {
    final prefs = await SharedPreferences.getInstance();
    final articlesJson = json.encode(
      articles.map((article) => article.toJson()).toList(),
    );
    await prefs.setString(_articlesKey, articlesJson);
  }

  Future<void> clearArticles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_articlesKey);
  }
}