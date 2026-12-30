import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';

/// Add / edit screen.
/// - book == null            -> add a book manually
/// - book from API search    -> add it to the list
/// - book already saved      -> edit it
class BookFormScreen extends StatefulWidget {
  final Book? book;

  const BookFormScreen({super.key, this.book});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _authorCtrl;
  late final TextEditingController _noteCtrl;
  late String _status;
  late double _rating;
  late final String _id;
  late final bool _isManual;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _isManual = b == null;
    _id = b?.id ?? 'manual_${DateTime.now().millisecondsSinceEpoch}';
    _titleCtrl = TextEditingController(text: b?.title ?? '');
    _authorCtrl = TextEditingController(
        text: (b == null || b.author == 'Unknown author') ? '' : b.author);
    _noteCtrl = TextEditingController(text: b?.note ?? '');
    _status = b?.status ?? kStatuses.first;
    _rating = b?.rating ?? 0;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final original = widget.book;
    final book = Book(
      id: _id,
      title: _titleCtrl.text.trim(),
      author: _authorCtrl.text.trim(),
      description: original?.description ?? '',
      thumbnail: original?.thumbnail ?? '',
      status: _status,
      rating: _rating,
      note: _noteCtrl.text.trim(),
    );

    final provider = context.read<BookProvider>();
    final existed = provider.contains(_id);
    await provider.saveBook(book);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(existed ? 'Book updated' : 'Book added')),
    );
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete book?'),
        content: const Text('This removes the book from your list.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<BookProvider>().deleteBook(_id);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();
    final isEditing = provider.contains(_id);
    final description = widget.book?.description ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit book' : 'Add book'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: _delete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: _titleCtrl,
                label: 'Title',
                icon: Icons.title,
                validator: (v) => Validators.notEmpty(v, 'Title'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _authorCtrl,
                label: 'Author',
                icon: Icons.person,
                validator: (v) => Validators.notEmpty(v, 'Author'),
              ),
              const SizedBox(height: 16),
              // ignore: deprecated_member_use
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Reading status',
                  prefixIcon: Icon(Icons.bookmark),
                  border: OutlineInputBorder(),
                ),
                items: kStatuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
              const SizedBox(height: 16),
              Text('Rating', style: Theme.of(context).textTheme.titleSmall),
              Row(
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    icon: Icon(
                      star <= _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    // Tap the same star again to clear the rating.
                    onPressed: () => setState(
                        () => _rating = (_rating == star) ? 0 : star.toDouble()),
                  );
                }),
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _noteCtrl,
                label: 'Notes (optional)',
                icon: Icons.notes,
                maxLines: 4,
              ),
              if (!_isManual && description.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('About this book',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(description, maxLines: 8, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: Text(isEditing ? 'Save changes' : 'Add to my list'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
