import 'package:flutter/material.dart';
import 'package:mobile/services/order_service.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/primary_button.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key, required this.service, required this.userId});

  final OrderService service;
  final int userId;

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  var _method = WalletTopUpMethod.shamCash;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _requestTopUp() {
    try {
      final amount = OrderService.parseAmount(_amount.text);
      widget.service.requestTopUp(
        userId: widget.userId,
        amount: amount,
        method: _method,
        reference: _reference.text,
      );
      _amount.clear();
      _reference.clear();
      FocusScope.of(context).unfocus();
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Top-up request sent for confirmation.')),
      );
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final userId = widget.userId;
    final balance = service.balanceFor(userId);
    final entries = service.topUpsFor(userId);
    final orders = service.walletOrdersFor(userId);
    final heading = Theme.of(context).textTheme.titleLarge;

    return Scaffold(
      backgroundColor: const Color(0xff200d17),
      appBar: AppBar(
        foregroundColor: AppColors.goldLight,
        title: const Text('My Wallet'),
      ),
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Balance: ${OrderService.formatAmount(balance)}',
              style: heading,
            ),
            const SizedBox(height: 24),
            Text('Request a Top-up', style: heading),
            const SizedBox(height: 12),
            DropdownButtonFormField<WalletTopUpMethod>(
              initialValue: _method,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppColors.goldLight),
              dropdownColor: const Color(0xff200d17),
              decoration: const InputDecoration(labelText: 'Transfer Method'),
              items: [
                for (final method in WalletTopUpMethod.values)
                  DropdownMenuItem(value: method, child: Text(method.label)),
              ],
              onChanged: (method) {
                if (method != null) setState(() => _method = method);
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Ask the library for the ${_method.label} transfer details. '
              'After transferring, enter the amount and transfer reference.',
              style: const TextStyle(color: AppColors.goldLight),
              textDirection: TextDirection.ltr,
            ),
            TextField(
              controller: _amount,
              style: const TextStyle(color: AppColors.goldLight),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Transferred Amount',
              ),
            ),
            TextField(
              controller: _reference,
              style: const TextStyle(color: AppColors.goldLight),
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Transfer Reference',
              ),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Submit Top-up Request',
              onPressed: _requestTopUp,
            ),
            const SizedBox(height: 24),
            Text('Top-up Requests', style: heading),
            if (entries.isEmpty) const Text('No top-up requests yet.'),
            for (final entry in entries.reversed)
              ListTile(
                title: Text(
                  '${entry.method.label} · ${OrderService.formatAmount(entry.amount)}',
                ),
                subtitle: Text('Reference: ${entry.reference}'),
                trailing: Text(
                  entry.confirmedAt == null
                      ? 'Pending Confirmation'
                      : 'Confirmed',
                ),
              ),
            const SizedBox(height: 16),
            if (orders.isNotEmpty)
              Text('Borrow Request Payments', style: heading),
            for (final order in orders.reversed)
              ListTile(
                title: Text('Request #${order.id}'),
                trailing: Text(switch (order.paymentStatus) {
                  'paid' => 'Paid',
                  'unpaid' =>
                    'Amount Due: ${OrderService.formatAmount(service.amountDue(order.id))}',
                  _ => 'Pending Approval',
                }),
              ),
          ],
        ),
      ),
    );
  }
}
