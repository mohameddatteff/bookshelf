import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

/// Talks to the Google Books REST API (no API key needed).
class BooksApi {
  static const String _baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  Future<List<Book>> search(String query) async {
    final uri = Uri.parse(_baseUrl).replace(
            queryParameters: {'q': query, 'maxResults': '20', 'key': 'AIzaSyBl3rPpberO1AGssEe66YET_Rq1p3Vazpw'},
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }

    // JSON parsing
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>?) ?? [];

    return items
        .map((item) => Book.fromApi(item as Map<String, dynamic>))
        .where((book) => book.id.isNotEmpty)
        .toList();
  }
}
