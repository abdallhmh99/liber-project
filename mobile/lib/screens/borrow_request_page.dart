import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/models/cart_item.dart';
import 'package:mobile/services/order_service.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/widgets/primary_button.dart';

class BorrowRequestPage extends StatefulWidget {
  const BorrowRequestPage({
    super.key,
    required this.items,
    required this.orderService,
    this.userId,
  });

  final List<CartItem> items;
  final OrderService orderService;
  final int? userId;

  @override
  State<BorrowRequestPage> createState() => _BorrowRequestPageState();
}

class _BorrowRequestPageState extends State<BorrowRequestPage> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();

  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final order = await widget.orderService.submitBorrowRequest(
        cart: widget.items,
        userId: widget.userId,
        address: _address.text.trim(),
        paymentInfo:  'Wallet',
      );
      if (!mounted) return;
      Navigator.of(context).pop<BorrowOrder>(order);
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Could not submit the request. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        backgroundColor: const Color(0xff200d17),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.goldLight,
          centerTitle: true,
          title: OrnamentedTitle(
  title: 'Borrow Request',
  color: AppColors.gold,
  style: Theme.of(context).textTheme.titleLarge?.copyWith(
    fontSize: 17,
  ),
),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Books to borrow',
                  style: Theme.of(context).textTheme.titleLarge,
                  
                ),
                const SizedBox(height: 12),
                for (final item in widget.items)
                  Card(
                    color: const Color(0xfff1debb),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      textColor: const Color(0xff382116),
                      iconColor: const Color(0xff785221),
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(item.book.title),
                      subtitle: Text(
                        '${item.book.author}\n'
                        'Quantity: ${item.quantity} · Return: '
                        '${dateFormat.format(item.returnDate)}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
                const SizedBox(height: 20),
                TextFormField(
                  style: const TextStyle(color: AppColors.lightText),
                  controller: _address,
                  enabled: !_submitting,
                  keyboardType: TextInputType.streetAddress,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Borrower address',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    border: OutlineInputBorder(),
                  ),
                  maxLength: 255,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your address.'
                      : null,
                ),
             
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Submit Request',
                  isLoading: _submitting,
                  onPressed: widget.items.isEmpty ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
