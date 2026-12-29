import 'package:flutter/material.dart';

import '../widgets/panel.dart';
import '../widgets/request_list.dart';
import 'request_details.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelTitle('Borrow requests'),
          const SizedBox(height: 18),
          const Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(label: Text('All statuses'), selected: true),
              ChoiceChip(label: Text('Preparing'), selected: false),
              ChoiceChip(label: Text('Shipped'), selected: false),
              ChoiceChip(label: Text('Received'), selected: false),
              FilterChip(
                label: Text('Unpaid only'),
                selected: false,
                onSelected: null,
              ),
            ],
          ),
          const SizedBox(height: 18),
          const RequestList(),
          const SizedBox(height: 18),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const RequestDetails(),
              ),
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Preview details'),
            ),
          ),
        ],
      ),
    );
  }
}
