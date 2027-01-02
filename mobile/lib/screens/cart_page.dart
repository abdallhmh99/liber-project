import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mobile/models/cart_item.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/screens/borrow_request_page.dart';
import 'package:mobile/services/order_service.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/widgets/primary_button.dart';

class CartPage extends StatefulWidget {
  final List<CartItem> items;
  final int? userId;
  final OrderService? orderService;
  final VoidCallback? onOpenWallet;
  final ValueChanged<List<CartItem>>? onContinue;

  const CartPage({
    super.key,
    required this.items,
    this.onContinue,
    this.userId,
    this.orderService,
    this.onOpenWallet,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static final _orderService = OrderService();
  late List<CartItem> cartItems;

  Future<void> _continueToBorrow() async {
    final items = List<CartItem>.unmodifiable(cartItems);
    final onContinue = widget.onContinue;
    if (onContinue != null) {
      onContinue(items);
      return;
    }

    final order = await Navigator.of(context).push<BorrowOrder>(
      MaterialPageRoute(
        builder: (_) => BorrowRequestPage(
          items: items,
          orderService: widget.orderService ?? _orderService,
          userId: widget.userId,
        ),
      ),
    );
    if (!mounted || order == null) return;

    setState(cartItems.clear);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Request #${order.id} submitted.')));
  }

  @override
  void initState() {
    super.initState();
    cartItems = List.from(widget.items);
  }

  void _updateQuantity(int index, int quantity) {
    final oldItem = cartItems[index];

    if (quantity < 1 || quantity > oldItem.book.quantity) {
      return;
    }

    setState(() {
      cartItems[index] = CartItem(
        book: oldItem.book,
        quantity: quantity,
        returnDate: oldItem.returnDate,
      );
    });
  }

  void _removeItem(int index) {
    setState(() {
      cartItems.removeAt(index);
    });
  }

  Future<void> _selectReturnDate(int index) async {
    final item = cartItems[index];

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: item.returnDate.isBefore(DateTime.now())
          ? DateTime.now()
          : item.returnDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.gold,
              onPrimary: Color(0xff200d17),
              surface: AppColors.card,
              onSurface: AppColors.lightText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() {
        item.returnDate = selectedDate;
      });
    }
  }

  int get totalBooks {
    return cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  Widget _buildBookImage(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 85,
        height: 115,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 85,
            height: 115,
            color: AppColors.card,
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppColors.goldLight,
              size: 35,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCartItem(int index) {
    final item = cartItems[index];
    final book = item.book;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffead5b2),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 7, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBookImage(book.coverUrl),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xff351b1b),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'serif',
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xff73513b),
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 12),

                // Quantity
                Row(
                  children: [
                    const Text(
                      'Quantity',
                      style: TextStyle(
                        color: Color(0xff351b1b),
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const Spacer(),

                    IconButton(
                      onPressed: item.quantity > 1
                          ? () => _updateQuantity(index, item.quantity - 1)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      color: const Color(0xff713b32),
                      visualDensity: VisualDensity.compact,
                    ),

                    Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        color: Color(0xff351b1b),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    IconButton(
                      onPressed: item.quantity < book.quantity
                          ? () => _updateQuantity(index, item.quantity + 1)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                      color: const Color(0xff713b32),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),

                const Divider(color: Color(0xffb99b72)),

                // Return Date
                InkWell(
                  onTap: () => _selectReturnDate(index),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Color(0xff713b32),
                        size: 19,
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          'Return: ${DateFormat('dd MMM yyyy').format(item.returnDate)}',
                          style: const TextStyle(
                            color: Color(0xff351b1b),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.edit_calendar,
                        color: Color(0xff713b32),
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Remove
          IconButton(
            onPressed: () => _removeItem(index),
            icon: const Icon(Icons.delete_outline),
            color: const Color(0xff9b3939),
            tooltip: 'Remove book',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff200d17),

      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 5),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    color: AppColors.goldLight,
                  ),

                  Expanded(
                    child: OrnamentedTitle(
                      title: 'My Cart',
                      color: AppColors.gold,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontSize: 23),
                    ),
                  ),

                  if (widget.onOpenWallet != null)
                    IconButton(
                      tooltip: 'My Wallet',
                      onPressed: widget.onOpenWallet,
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      color: AppColors.goldLight,
                    )
                  else
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.goldLight,
                      size: 27,
                    ),

                  const SizedBox(width: 8),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // Section title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your Selected Books',
                  style: TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'serif',
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Cart items
            Expanded(
              child: cartItems.isEmpty
                  ? _buildEmptyCart()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        return _buildCartItem(index);
                      },
                    ),
            ),

            // Bottom summary
            if (cartItems.isNotEmpty) _buildBottomSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            color: AppColors.gold,
            size: 65,
          ),

          const SizedBox(height: 15),

          const Text(
            'Your Cart is Empty',
            style: TextStyle(
              color: AppColors.goldLight,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'serif',
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Add some books to begin your journey.',
            style: TextStyle(color: AppColors.lightText, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSummary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(
          top: BorderSide(
            color: AppColors.gold.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Books',
                style: TextStyle(color: AppColors.lightText, fontSize: 16),
              ),

              Text(
                '$totalBooks',
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          PrimaryButton(
            label: 'Continue to Borrow',
            height: 54,
            onPressed: _continueToBorrow,
          ),
        ],
      ),
    );
  }
}
