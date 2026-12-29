import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/models/borrow_order_item.dart';
import 'package:mobile/theme/app_theme.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.order,
    this.onTap,
    this.showAllItems = false,
  });

  final BorrowOrder order;
  final VoidCallback? onTap;
  final bool showAllItems;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.goldDark),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          borderRadius: BorderRadius.circular(9),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AppColors.gold),
              gradient: const LinearGradient(
                colors: [
                  AppColors.parchmentDark,
                  AppColors.parchmentLight,
                  Color(0xFFF2CFAB),
                  AppColors.parchmentWarm,
                ],
                stops: [0, .1, .62, 1],
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                child: _content(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    // Keep each cover paired with its own due date, without reordering the model.
    final items = [...order.items]
      ..sort((a, b) => a.returnDate.compareTo(b.returnDate));
    final status = _StatusBadge(order.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showAllItems || items.isEmpty) ...[
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Request #${order.id}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
              status,
            ],
          ),
          const Divider(color: AppColors.goldDark),
        ],
        if (items.isEmpty)
          const Text(
            'No book details available',
            style: TextStyle(color: AppColors.inkSoft),
          )
        else if (showAllItems)
          for (final item in items) ...[
            if (item != items.first) const Divider(color: AppColors.gold),
            _BookRow(item: item),
          ]
        else
          _BookRow(
            item: items.first,
            status: status,
            extraBooks: items.length - 1,
          ),
      ],
    );
  }
}

class _BookRow extends StatelessWidget {
  const _BookRow({required this.item, this.status, this.extraBooks = 0});

  final BorrowOrderItem item;
  final Widget? status;
  final int extraBooks;

  @override
  Widget build(BuildContext context) {
    final book = item.book;
    final translation = book.translations['en'];
    final title = translation?.title ?? book.title;
    final cover = translation?.thumbnailUrl ?? book.thumbnailUrl;
    final detailed = status == null;
    final date = DateFormat(
      detailed ? 'MMM d, y' : 'MMM d',
      'en_US',
    ).format(item.returnDate);
    final theme = Theme.of(context).textTheme;
    final compact =
        MediaQuery.sizeOf(context).width < 335 ||
        MediaQuery.textScalerOf(context).scale(14) > 17;

    return Row(
      children: [
        Badge(
          isLabelVisible: extraBooks > 0,
          backgroundColor: AppColors.cardDark,
          textColor: AppColors.goldLight,
          offset: const Offset(-3, -4),
          label: Text(
            '+$extraBooks',
            semanticsLabel: extraBooks == 1
                ? 'One more title'
                : '$extraBooks more titles',
          ),
          child: Container(
            width: 36,
            height: 48,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 3,
                  offset: Offset(1, 2),
                ),
              ],
            ),
            child: Image.asset(
              '${ApiConfig.imageBaseUrl}$cover',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.menu_book, color: AppColors.goldLight),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: detailed ? null : 2,
                overflow: detailed ? null : TextOverflow.ellipsis,
                style: theme.bodyLarge?.copyWith(
                  color: AppColors.ink,
                  fontSize: detailed ? 15 : 14,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: [
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.inkSoft,
                        size: 14,
                      ),
                    ),
                    TextSpan(text: ' Return: $date'),
                    if (detailed) TextSpan(text: '  ·  Qty: ${item.quantity}'),
                  ],
                ),
                style: theme.bodyMedium?.copyWith(
                  color: AppColors.inkSoft,
                  fontSize: 13,
                ),
              ),
              if (compact && status != null) ...[
                const SizedBox(height: 6),
                status!,
              ],
            ],
          ),
        ),
        if (!compact && status != null) ...[const SizedBox(width: 8), status!],
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);
  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (status) {
      'preparing' => (
        'Preparing',
        Icons.hourglass_top_rounded,
        const Color(0xFFE4B16E),
      ),
      'shipped' => (
        'On the Way',
        Icons.local_shipping_outlined,
        AppColors.badgeBg,
      ),
      'received' => (
        'Received',
        Icons.check_circle_outline,
        const Color(0xFFA6BC8B),
      ),
      _ => ('Unknown', Icons.help_outline, AppColors.parchmentLight),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.badgeText.withValues(alpha: .45)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.badgeText),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.badgeText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
