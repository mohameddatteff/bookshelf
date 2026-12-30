const List<String> kStatuses = ['Want to Read', 'Reading', 'Finished'];

class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String thumbnail;
  final String status;
  final double rating; // 0 - 5
  final String note;

  const Book({
    required this.id,
    required this.title,
    this.author = 'Unknown author',
    this.description = '',
    this.thumbnail = '',
    this.status = 'Want to Read',
    this.rating = 0,
    this.note = '',
  });

  /// Builds a Book from one item of the Google Books API response.
  factory Book.fromApi(Map<String, dynamic> json) {
    final info = (json['volumeInfo'] as Map<String, dynamic>?) ?? {};
    final authors = info['authors'] as List<dynamic>?;
    final images = info['imageLinks'] as Map<String, dynamic>?;
    final thumb = (images?['thumbnail'] as String?) ?? '';

    return Book(
      id: (json['id'] as String?) ?? '',
      title: (info['title'] as String?) ?? 'Untitled',
      author: (authors != null && authors.isNotEmpty)
          ? authors.join(', ')
          : 'Unknown author',
      description: (info['description'] as String?) ?? '',
      // The API returns http links, Android blocks them, so use https.
      thumbnail: thumb.replaceFirst('http://', 'https://'),
    );
  }

  /// Used to store the book in Hive.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'author': author,
        'description': description,
        'thumbnail': thumbnail,
        'status': status,
        'rating': rating,
        'note': note,
      };

  factory Book.fromMap(Map<dynamic, dynamic> map) => Book(
        id: map['id'] as String,
        title: map['title'] as String,
        author: (map['author'] as String?) ?? 'Unknown author',
        description: (map['description'] as String?) ?? '',
        thumbnail: (map['thumbnail'] as String?) ?? '',
        status: (map['status'] as String?) ?? 'Want to Read',
        rating: ((map['rating'] as num?) ?? 0).toDouble(),
        note: (map['note'] as String?) ?? '',
      );

  Book copyWith({
    String? title,
    String? author,
    String? status,
    double? rating,
    String? note,
  }) =>
      Book(
        id: id,
        title: title ?? this.title,
        author: author ?? this.author,
        description: description,
        thumbnail: thumbnail,
        status: status ?? this.status,
        rating: rating ?? this.rating,
        note: note ?? this.note,
      );
}
