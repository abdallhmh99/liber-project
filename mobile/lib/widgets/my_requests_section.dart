import 'package:flutter/material.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/widgets/request_card.dart';
import 'package:mobile/widgets/request_preview.dart';

class MyRequestsSection extends StatefulWidget {
  const MyRequestsSection({super.key, required this.loadOrders});

  final Future<List<BorrowOrder>> Function() loadOrders;

  @override
  State<MyRequestsSection> createState() => _MyRequestsSectionState();
}

class _MyRequestsSectionState extends State<MyRequestsSection> {
  late Future<List<BorrowOrder>> _orders = _load();

  Future<List<BorrowOrder>> _load() async {
    final orders = [...await widget.loadOrders()];
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  @override
  void didUpdateWidget(MyRequestsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loadOrders != widget.loadOrders) {
      _orders = _load();
    }
  }

  void _showRequests(String title, List<BorrowOrder> orders) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.card,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .82,
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: AppColors.goldLight),
                  ),
                ),
                CloseButton(color: AppColors.goldLight),
                const SizedBox(width: 4),
              ],
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, index) =>
                    RequestCard(order: orders[index], showAllItems: true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<BorrowOrder>>(
      future: _orders,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final orders = loading
            ? <BorrowOrder>[]
            : snapshot.data ?? <BorrowOrder>[];
        return Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: OrnamentedTitle(
                    title: 'My Requests',
                    style: TextStyle(color: AppColors.goldLight, fontSize: 19),
                  ),
                ),
                if (orders.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _showRequests('My Requests', orders),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.goldLight,
                    ),
                    label: const Text('See All'),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    iconAlignment: IconAlignment.end,
                  ),
              ],
            ),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(18),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (snapshot.hasError)
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _orders = _load();
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Couldn’t load requests. Retry'),
              )
            else if (orders.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No requests yet',
                  style: TextStyle(color: AppColors.lightText),
                ),
              )
            else
              RequestCard(
                order: orders.first,
                onTap: () => _showRequests('Request details', [orders.first]),
              ),
            TextButton.icon(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                useSafeArea: true,
                isScrollControlled: true,
                showDragHandle: true,
                backgroundColor: AppColors.card,
                builder: (_) => const RequestPreview(),
              ),
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Preview details'),
            ),
          ],
        );
      },
    );
  }
}
