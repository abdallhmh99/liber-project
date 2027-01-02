
import 'package:flutter/material.dart';

import 'package:mobile/models/my_order.dart';
import 'package:mobile/services/my_orders_service.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/primary_button.dart';

class MyOrdersPage extends StatefulWidget {
  final Locale? locale;

  const MyOrdersPage({
    super.key,
    this.locale,
  });

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  final MyOrdersService _ordersService = MyOrdersService();

  List<MyOrder> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;

  Locale get _currentLocale =>
      widget.locale ??
          Localizations.maybeLocaleOf(context) ??
          const Locale('en');

  bool get _isArabic => _currentLocale.languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final orders = await _ordersService.fetchMyOrders();

      if (!mounted) return;

      setState(() {
        _orders = orders;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  String _text(String english, String arabic) {
    return _isArabic ? arabic : english;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _statusText(String status) {
    switch (status) {
      case 'preparing':
        return _text('Preparing', 'قيد التحضير');
      case 'shipped':
        return _text('Shipped', 'تم الإرسال');
      case 'received':
        return _text('Received', 'مستلمة');
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'preparing':
        return const Color(0xFFD6B66C);
      case 'shipped':
        return const Color(0xFF9BADE0);
      case 'received':
        return const Color(0xFF91C5A0);
      default:
        return AppColors.gold;
    }
  }

  Future<void> _confirmReceipt(MyOrder order) async {
    try {
      final updatedOrder = await _ordersService.confirmReceipt(
        orderId: order.id,
        userId: order.userId,
      );

      if (!mounted) return;

      setState(() {
        final index = _orders.indexWhere(
              (item) => item.id == order.id,
        );

        if (index != -1) {
          _orders[index] = updatedOrder;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              'Receipt confirmed successfully.',
              'تم تأكيد استلام الطلب بنجاح.',
            ),
          ),
          backgroundColor: AppColors.goldDark,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              'Could not confirm receipt.',
              'تعذّر تأكيد الاستلام.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF1C0B16),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF361726),
                Color(0xFF28101E),
                Color(0xFF1C0B16),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                _buildHeader(),
                const SizedBox(height: 8),
                Expanded(
                  child: _buildOrdersContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.maybePop(context);
            },
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.goldLight,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '✧',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _text('My Orders', 'طلباتي'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                      color: AppColors.goldLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '✧',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildOrdersContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.goldLight,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _text(
                  'Something went wrong while loading orders.',
                  'حدث خطأ أثناء تحميل الطلبات.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.lightText,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: _text('Try Again', 'إعادة المحاولة'),
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _loadOrders();
                },
              ),
            ],
          ),
        ),
      );
    }

    if (_orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.menu_book_outlined,
              size: 64,
              color: AppColors.gold,
            ),
            const SizedBox(height: 16),
            Text(
              _text(
                'You have no orders yet.',
                'ليس لديك أي طلبات حتى الآن.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.lightText,
                fontSize: 17,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        return _buildOrderCard(_orders[index]);
      },
    );
  }

  Widget _buildOrderCard(MyOrder order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.85),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.all(5),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.38),
                width: 0.7,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _text(
                          'Order #${order.id}',
                          'رقم الطلب: ${order.id}',
                        ),
                        style: const TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(order.status),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.gold,
                      size: 15,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _text('Order date: ', 'تاريخ الطلب: '),
                      style: const TextStyle(
                        color: AppColors.lightTextSoft,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      _formatDate(order.createdAt),
                      style: const TextStyle(
                        color: AppColors.lightText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppColors.gold.withValues(alpha: 0.35),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(
                        Icons.auto_awesome,
                        color: AppColors.gold,
                        size: 14,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: AppColors.gold.withValues(alpha: 0.35),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                ...order.items.map(
                      (item) => _buildOrderItem(item),
                ),

                if (order.status == 'shipped') ...[
                  const SizedBox(height: 4),
                  PrimaryButton(
                    label: _text(
                      'Confirm Receipt',
                      'تأكيد الاستلام',
                    ),
                    onPressed: () => _confirmReceipt(order),
                    height: 48,
                  ),
                ],
              ],
            ),
          ),

          Positioned(
            top: 3,
            left: 3,
            child: _buildCornerOrnament(),
          ),
          Positioned(
            top: 3,
            right: 3,
            child: _buildCornerOrnament(),
          ),
          Positioned(
            bottom: 3,
            left: 3,
            child: _buildCornerOrnament(),
          ),
          Positioned(
            bottom: 3,
            right: 3,
            child: _buildCornerOrnament(),
          ),
        ],
      ),
    );
  }

  Widget _buildCornerOrnament() {
    return const Icon(
      Icons.auto_awesome,
      size: 11,
      color: AppColors.gold,
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.75),
          width: 0.8,
        ),
      ),
      child: Text(
        _statusText(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildOrderItem(dynamic item) {
    final book = item.book;

    final translatedBook = _isArabic
        ? null
        : book.translations['en'];

    final title = _isArabic
        ? book.title
        : translatedBook?.title ?? book.title;

    final author = _isArabic
        ? book.author
        : translatedBook?.author ?? book.author;

    final thumbnailPath = _isArabic
        ? book.thumbnailUrl
        : translatedBook?.thumbnailUrl ?? book.thumbnailUrl;

    final imagePath = thumbnailPath == null ||
        thumbnailPath.isEmpty
        ? null
        : 'lib/assets/catalog/$thumbnailPath';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFF291522),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.55),
                width: 0.8,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: SizedBox(
                width: 66,
                height: 92,
                child: imagePath == null
                    ? _buildBookPlaceholder()
                    : Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildBookPlaceholder();
                  },
                ),
              ),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    height: 1.35,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.lightTextSoft,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 9),

                _buildBookDetail(
                  Icons.copy_outlined,
                  _text(
                    'Quantity: ${item.quantity}',
                    'الكمية: ${item.quantity}',
                  ),
                ),

                const SizedBox(height: 5),

                _buildBookDetail(
                  Icons.event_available_outlined,
                  _text(
                    'Return date: ${_formatDate(item.returnDate)}',
                    'تاريخ الإرجاع: ${_formatDate(item.returnDate)}',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookDetail(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 13,
          color: AppColors.gold,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.lightText,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookPlaceholder() {
    return Container(
      color: const Color(0xFF392132),
      alignment: Alignment.center,
      child: const Icon(
        Icons.menu_book_outlined,
        color: AppColors.gold,
        size: 30,
      ),
    );
  }
}
