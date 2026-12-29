import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/widgets/app_card.dart';
import 'package:mobile/widgets/primary_button.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key, required this.returnDates});

  final List<DateTime?> returnDates;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const BackButton(color: AppColors.goldLight),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Checkout',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                      Image.asset('lib/assets/images/logo.png', width: 48),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: AppColors.goldDark),
                  const SizedBox(height: 14),
                  _returnSummary(context),
                  const SizedBox(height: 20),
                  const OrnamentedTitle(title: 'Delivery'),
                  const SizedBox(height: 12),
                  TextField(
                    style: const TextStyle(color: AppColors.lightText),
                    keyboardType: TextInputType.streetAddress,
                    maxLines: 2,
                    decoration: _field(
                      'Delivery address',
                      Icons.location_on_outlined,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const OrnamentedTitle(title: 'Payment'),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    style: Theme.of(context).textTheme.titleSmall,
                    decoration: _field(
                      'Payment method',
                      Icons.payments_outlined,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Cash',
                        child: Text('Cash on delivery'),
                      ),
                      DropdownMenuItem(
                        value: 'Transfer',
                        child: Text('Bank transfer'),
                      ),
                    ],
                    // The form displays the choice without processing a payment.
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    style: const TextStyle(color: AppColors.lightText),
                    decoration: _field(
                      'Payment reference',
                      Icons.receipt_long_outlined,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Preview only. Leave personal and payment details blank.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Confirm Request',
                    onPressed: () => _showPreview(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _returnSummary(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_outlined, color: AppColors.goldLight),
              const SizedBox(width: 10),
              Expanded(child: Text('Return dates', style: text.labelLarge)),
            ],
          ),
          for (int i = 0; i < returnDates.length; i++) ...[
            const Divider(color: AppColors.goldDark, height: 22),
            Row(
              children: [
                Expanded(child: Text('Book ${i + 1}', style: text.titleSmall)),
                Flexible(
                  child: Text(
                    returnDates[i] == null
                        ? 'Not selected'
                        : dates.formatMediumDate(returnDates[i]!),
                    textAlign: TextAlign.end,
                    style: text.titleSmall,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _field(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.lightTextSoft),
      filled: true,
      fillColor: AppColors.card,
      prefixIcon: Icon(icon, color: AppColors.goldLight),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.goldDark),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  void _showPreview(BuildContext context) {
    FocusScope.of(context).unfocus();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request preview'),
        content: const Text(
          'No request was sent and no payment was made.',
          style: TextStyle(color: AppColors.lightText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
