import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/book_provider.dart';
import '../widgets/book_card.dart';
import 'book_form_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    context.read<BookProvider>().search(_ctrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _ctrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Search books by title or author',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: _search,
              ),
            ),
          ),
        ),
        Expanded(child: _body(provider)),
      ],
    );
  }

  Widget _body(BookProvider provider) {
    // Loading state
    if (provider.searching) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state
    if (provider.searchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(provider.searchError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: provider.retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Nothing searched yet
    if (!provider.hasSearched) {
      return const Center(
        child: Text('Search for a book to get started'),
      );
    }

    // No results
    if (provider.results.isEmpty) {
      return const Center(child: Text('No books found'));
    }

    // Results
    return ListView.builder(
      itemCount: provider.results.length,
      itemBuilder: (context, index) {
        final book = provider.results[index];
        final saved = provider.contains(book.id);

        return BookCard(
          book: book,
          trailing: Icon(
            saved ? Icons.check_circle : Icons.add_circle_outline,
            color: saved ? Colors.green : null,
          ),
          onTap: () {
            // If already saved, open the saved copy so edits are not lost.
            final target = provider.byId(book.id) ?? book;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookFormScreen(book: target),
              ),
            );
          },
        );
      },
    );
  }
}
