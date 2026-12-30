import 'package:flutter_test/flutter_test.dart';

import 'package:bookshelf/models/book.dart';
import 'package:bookshelf/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
    });

    test('password', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirm password', () {
      final check = Validators.confirmPassword(() => 'secret1');
      expect(check('other'), isNotNull);
      expect(check('secret1'), isNull);
    });
  });

  group('Book', () {
    test('fromApi parses JSON and upgrades the cover link to https', () {
      final book = Book.fromApi({
        'id': 'abc',
        'volumeInfo': {
          'title': 'Dune',
          'authors': ['Frank Herbert'],
          'imageLinks': {'thumbnail': 'http://example.com/c.jpg'},
        },
      });
      expect(book.id, 'abc');
      expect(book.title, 'Dune');
      expect(book.author, 'Frank Herbert');
      expect(book.thumbnail, 'https://example.com/c.jpg');
    });

    test('fromApi handles missing fields', () {
      final book = Book.fromApi({'id': 'x'});
      expect(book.title, 'Untitled');
      expect(book.author, 'Unknown author');
    });

    test('toMap / fromMap round trip', () {
      const original = Book(
        id: '1',
        title: 'T',
        author: 'A',
        status: 'Finished',
        rating: 4,
        note: 'good',
      );
      final copy = Book.fromMap(original.toMap());
      expect(copy.status, 'Finished');
      expect(copy.rating, 4);
      expect(copy.note, 'good');
    });
  });
}
