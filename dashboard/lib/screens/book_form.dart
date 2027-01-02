import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/dashboard_api.dart';

class BookForm extends StatefulWidget {
  const BookForm({
    super.key,
    required this.api,
    this.ownerToken,
    this.catalog,
    this.onSignIn,
  });

  final DashboardApi api;
  final String? ownerToken;
  final Future<List<Book>>? catalog;
  final VoidCallback? onSignIn;

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final author = TextEditingController();
  final category = TextEditingController();
  final quantity = TextEditingController();
  final price = TextEditingController();
  final description = TextEditingController();
  Uint8List? cover;
  String? coverName;
  String? error;
  bool choosingCover = false;
  bool saving = false;
  bool sessionExpired = false;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    category.dispose();
    quantity.dispose();
    price.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> chooseCover() async {
    setState(() => choosingCover = true);
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Book covers',
            extensions: ['jpg', 'jpeg', 'png', 'webp'],
            mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
            uniformTypeIdentifiers: [
              'public.jpeg',
              'public.png',
              'org.webmproject.webp',
            ],
          ),
        ],
      );
      if (file == null || !mounted) return;
      final length = await file.length();
      const maxBytes = 2 * 1024 * 1024;
      if (!mounted) return;
      if (length == 0 || length > maxBytes) {
        setState(() {
          cover = null;
          coverName = null;
          error = 'Choose a cover image up to 2 MB.';
        });
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty || bytes.length > maxBytes) {
        setState(() {
          cover = null;
          coverName = null;
          error = 'Choose a cover image up to 2 MB.';
        });
        return;
      }
      setState(() {
        cover = bytes;
        coverName = file.name;
        error = null;
      });
    } catch (_) {
      if (mounted) setState(() => error = 'Could not open the selected image.');
    } finally {
      if (mounted) setState(() => choosingCover = false);
    }
  }

  Future<void> saveBook() async {
    final token = widget.ownerToken;
    final image = cover;
    final imageName = coverName;
    if (saving || token == null || image == null || imageName == null) return;
    if (!formKey.currentState!.validate()) return;

    setState(() {
      saving = true;
      error = null;
    });
    try {
      final book = await widget.api.addBook(
        token: token,
        title: title.text.trim(),
        author: author.text.trim(),
        categoryId: int.parse(category.text.trim()),
        quantity: int.parse(quantity.text.trim()),
        price: price.text.trim(),
        description: description.text.trim(),
        coverName: imageName,
        cover: image,
      );
      if (!mounted) return;
      Navigator.pop(context, book);
    } on DashboardApiError catch (failure) {
      if (!mounted) return;
      setState(() {
        sessionExpired = failure.statusCode == 401;
        error = sessionExpired
            ? 'Your session expired. Sign in again to save the book.'
            : failure.message;
      });
    } catch (_) {
      if (mounted) setState(() => error = 'Could not confirm the save.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String? validateText(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required.';
    if (text.runes.length > 255) return 'Use up to 255 characters.';
    return null;
  }

  String? validatePositiveInteger(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < 1) return 'Enter a positive whole number.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !saving,
      child: AlertDialog(
        insetPadding: const EdgeInsets.all(14),
        scrollable: true,
        title: const Text('Add book'),
        content: SizedBox(
          width: 500,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                const SizedBox(height: 2),
                TextFormField(
                  controller: title,
                  enabled: !saving,
                  validator: validateText,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextFormField(
                  controller: author,
                  enabled: !saving,
                  validator: validateText,
                  decoration: const InputDecoration(labelText: 'Author'),
                ),
                TextFormField(
                  controller: category,
                  enabled: !saving,
                  validator: validatePositiveInteger,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Category ID',
                    hintText: 'ID of an existing category',
                  ),
                ),
                if (widget.catalog != null)
                  FutureBuilder<List<Book>>(
                    future: widget.catalog,
                    builder: (context, snapshot) {
                      final categories = {
                        for (final book in snapshot.data ?? const <Book>[])
                          book.categoryId: book.category,
                      };
                      if (categories.isEmpty) return const SizedBox.shrink();
                      return Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final entry in categories.entries)
                            ActionChip(
                              label: Text(entry.value),
                              onPressed: saving
                                  ? null
                                  : () => category.text = entry.key.toString(),
                            ),
                        ],
                      );
                    },
                  ),
                TextFormField(
                  controller: quantity,
                  enabled: !saving,
                  validator: validatePositiveInteger,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Available copies',
                  ),
                ),
                TextFormField(
                  controller: price,
                  enabled: !saving,
                  validator: (value) {
                    final number = double.tryParse(value?.trim() ?? '');
                    if (number == null || !number.isFinite || number < 0) {
                      return 'Enter a price of zero or more.';
                    }
                    return null;
                  },
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
                TextFormField(
                  controller: description,
                  enabled: !saving,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: saving || choosingCover ? null : chooseCover,
                      icon: const Icon(Icons.image_outlined),
                      label: Text(
                        cover == null ? 'Choose cover' : 'Change cover',
                      ),
                    ),
                    Text(coverName ?? 'JPG, PNG or WebP · up to 2 MB'),
                  ],
                ),
                if (cover != null)
                  Image.memory(
                    cover!,
                    width: 72,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.image_not_supported_outlined),
                  ),
                if (widget.ownerToken == null)
                  const Text('Sign in as a library owner to save books.'),
                if (error != null)
                  Text(error!, style: TextStyle(color: colors.error)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          if (widget.onSignIn != null &&
              (widget.ownerToken == null || sessionExpired))
            TextButton(
              onPressed: widget.onSignIn,
              child: const Text('Sign in'),
            ),
          FilledButton(
            onPressed:
                saving ||
                    choosingCover ||
                    sessionExpired ||
                    cover == null ||
                    widget.ownerToken == null
                ? null
                : saveBook,
            child: Text(saving ? 'Saving…' : 'Save book'),
          ),
        ],
      ),
    );
  }
}
