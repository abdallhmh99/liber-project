import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';

class RequestPreview extends StatelessWidget {
  const RequestPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Request details', style: text.titleLarge),
                ),
                const CloseButton(color: AppColors.goldLight),
              ],
            ),
            const Divider(color: AppColors.goldDark),
            _row(context, 'Request ID'),
            _row(context, 'Request date'),
            _row(context, 'Delivery address'),
            _row(context, 'Payment status'),
            const SizedBox(height: 12),
            const OrnamentedTitle(title: 'Books'),
            _row(context, 'Book title'),
            _row(context, 'Quantity'),
            _row(context, 'Return date'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              style: text.titleSmall,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Request status',
                labelStyle: const TextStyle(color: AppColors.goldLight),
                prefixIcon: const Icon(
                  Icons.local_shipping_outlined,
                  color: AppColors.goldLight,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'Preparing', child: Text('Preparing')),
                DropdownMenuItem(value: 'Shipped', child: Text('Shipped')),
                DropdownMenuItem(value: 'Received', child: Text('Received')),
              ],
              // The dropdown resets when the preview closes.
              onChanged: (_) {},
            ),
            const SizedBox(height: 12),
            Text('Preview only. Changes are not saved.', style: text.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          const Text('—', style: TextStyle(color: AppColors.goldLight)),
        ],
      ),
    );
  }
}
