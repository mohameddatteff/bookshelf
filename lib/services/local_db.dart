import 'package:hive_flutter/hive_flutter.dart';

import '../models/book.dart';

/// Local storage using Hive. Each user gets their own box,
/// so two accounts on one phone never see each other's books.
class LocalDb {
  Box<dynamic>? _box;

  Future<void> open(String uid) async {
    await _box?.close();
    _box = await Hive.openBox<dynamic>('books_$uid');
  }

  Future<void> close() async {
    await _box?.close();
    _box = null;
  }

  // READ
  List<Book> getAll() {
    final box = _box;
    if (box == null) return [];
    return box.values
        .map((e) => Book.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  // CREATE + UPDATE (same id overwrites)
  Future<void> put(Book book) async {
    await _box?.put(book.id, book.toMap());
  }

  // DELETE
  Future<void> delete(String id) async {
    await _box?.delete(id);
  }
}
