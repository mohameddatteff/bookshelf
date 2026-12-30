import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/books_api.dart';
import '../services/local_db.dart';

class BookProvider extends ChangeNotifier {
  final BooksApi _api = BooksApi();
  final LocalDb _db = LocalDb();

  String? _uid;

  // Reading list (local storage)
  List<Book> _myBooks = [];

  // Search state (REST API)
  List<Book> _results = [];
  bool _searching = false;
  bool _hasSearched = false;
  String? _searchError;
  String _lastQuery = '';

  List<Book> get myBooks => List.unmodifiable(_myBooks);
  List<Book> get results => List.unmodifiable(_results);
  bool get searching => _searching;
  bool get hasSearched => _hasSearched;
  String? get searchError => _searchError;

  bool contains(String id) => _myBooks.any((b) => b.id == id);

  Book? byId(String id) {
    for (final b in _myBooks) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Called when the logged-in user changes.
  Future<void> setUser(String? uid) async {
    if (uid == _uid) return;
    _uid = uid;

    if (uid == null) {
      await _db.close();
      _myBooks = [];
      _results = [];
      _hasSearched = false;
      _searchError = null;
      notifyListeners();
      return;
    }

    await _db.open(uid);
    _myBooks = _db.getAll();
    _sort();
    notifyListeners();
  }

  // ---------- CRUD ----------

  /// Create or update (same id = update).
  Future<void> saveBook(Book book) async {
    await _db.put(book);
    final index = _myBooks.indexWhere((b) => b.id == book.id);
    if (index == -1) {
      _myBooks.add(book);
    } else {
      _myBooks[index] = book;
    }
    _sort();
    notifyListeners();
  }

  Future<void> deleteBook(String id) async {
    await _db.delete(id);
    _myBooks.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  void _sort() {
    _myBooks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }

  // ---------- API search ----------

  Future<void> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    _lastQuery = q;
    _searching = true;
    _searchError = null;
    _hasSearched = true;
    notifyListeners();

    try {
      _results = await _api.search(q);
    } on SocketException {
      _results = [];
      _searchError = 'No internet connection.';
    } on TimeoutException {
      _results = [];
      _searchError = 'The request timed out. Try again.';
    } catch (e) {
      _results = [];
      _searchError = 'Could not load books. ($e)';
    }

    _searching = false;
    notifyListeners();
  }

  Future<void> retry() => search(_lastQuery);
}
