import 'package:flutter/material.dart';
import 'package:mobile/screens/checkout_page.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/widgets/borrow_cart_card.dart';
import 'package:mobile/widgets/primary_button.dart';

class BorrowCartPage extends StatefulWidget {
  const BorrowCartPage({super.key});

  @override
  State<BorrowCartPage> createState() => _BorrowCartPageState();
}

class _BorrowCartPageState extends State<BorrowCartPage> {
  bool showPreview = false;

  // Only the dates displayed on the two preview cards live here.
  final List<DateTime?> returnDates = [null, null];

  void togglePreview() {
    setState(() {
      showPreview = !showPreview;
      returnDates.fillRange(0, returnDates.length, null);
    });
  }

  void openCheckout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CheckoutPage(returnDates: returnDates)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const BackButton(color: AppColors.goldLight),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Borrow Cart', style: text.titleLarge),
                        ),
                      ),
                      Image.asset('lib/assets/images/logo.png', width: 48),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: AppColors.goldDark),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        children: [
                          if (showPreview) ...[
                            const OrnamentedTitle(title: 'Your books'),
                            const SizedBox(height: 8),
                            Text(
                              'Choose a return date for each book.',
                              textAlign: TextAlign.center,
                              style: text.titleSmall,
                            ),
                            const SizedBox(height: 20),
                            for (int i = 0; i < returnDates.length; i++) ...[
                              if (i > 0) const SizedBox(height: 14),
                              BorrowCartCard(
                                number: i + 1,
                                returnDate: returnDates[i],
                                onDateSelected: (date) =>
                                    setState(() => returnDates[i] = date),
                              ),
                            ],
                          ] else ...[
                            const SizedBox(height: 32),
                            Image.asset(
                              'lib/assets/images/logo.png',
                              width: 116,
                            ),
                            const SizedBox(height: 24),
                            const OrnamentedTitle(title: 'Empty cart'),
                            const SizedBox(height: 12),
                            Text(
                              'Books you select will appear here.',
                              style: text.titleSmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: 20),
                          TextButton.icon(
                            onPressed: togglePreview,
                            icon: Icon(
                              showPreview
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                            label: Text(
                              showPreview ? 'Hide preview' : 'Preview layout',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.add_circle_outline),
                    label: Text(
                      showPreview ? 'Add more books' : 'Browse books',
                    ),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'Proceed to Checkout',
                    onPressed: showPreview ? openCheckout : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
