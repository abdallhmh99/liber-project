import 'package:flutter/material.dart';

import '../widgets/panel.dart';

class RequestDetails extends StatelessWidget {
  const RequestDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.all(14),
      scrollable: true,
      title: const Text('Request details'),
      content: SizedBox(
        width: 480,
        child: Column(
          children: [
            const DetailRow('Request ID', '—'),
            const DetailRow('Borrower', '—'),
            const DetailRow('Date', '—'),
            const DetailRow('Address', '—'),
            const Divider(),
            const DetailRow('Book', '—'),
            const DetailRow('Quantity', '—'),
            const DetailRow('Return by', '—'),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Request status'),
              items: const [
                DropdownMenuItem(value: 'Preparing', child: Text('Preparing')),
                DropdownMenuItem(value: 'Shipped', child: Text('Shipped')),
                DropdownMenuItem(value: 'Received', child: Text('Received')),
              ],
              onChanged: (_) {},
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Payment status'),
              items: const [
                DropdownMenuItem(value: 'Unpaid', child: Text('Unpaid')),
                DropdownMenuItem(value: 'Paid', child: Text('Paid')),
              ],
              onChanged: (_) {},
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        const FilledButton(onPressed: null, child: Text('Save changes')),
      ],
    );
  }
}
