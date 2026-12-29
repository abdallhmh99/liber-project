import 'package:flutter/material.dart';

class BookForm extends StatelessWidget {
  const BookForm({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.all(14),
      scrollable: true,
      title: const Text('Add book'),
      content: const SizedBox(
        width: 500,
        child: Column(
          spacing: 16,
          children: [
            SizedBox(height: 2),
            TextField(decoration: InputDecoration(labelText: 'Title')),
            TextField(decoration: InputDecoration(labelText: 'Author')),
            TextField(decoration: InputDecoration(labelText: 'Category')),
            TextField(
              decoration: InputDecoration(labelText: 'Available copies'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              decoration: InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            TextField(
              decoration: InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const FilledButton(onPressed: null, child: Text('Save book')),
      ],
    );
  }
}
