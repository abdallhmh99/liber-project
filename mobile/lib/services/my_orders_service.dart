import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mobile/models/my_order.dart';

class MyOrdersService {
  static const String _filePath =
      'lib/assets/catalog/my_orders_preview.json';

  List<MyOrder>? _orders;

  Future<void> _ensureLoaded() async {
    if (_orders != null) return;

    final content = await rootBundle.loadString(_filePath);
    final data = jsonDecode(content) as Map<String, dynamic>;

    _orders = (data['orders'] as List)
        .map((item) => MyOrder.fromJson(
      item as Map<String, dynamic>,
    ))
        .toList();
  }

  Future<List<MyOrder>> fetchMyOrders({int userId = 101}) async {
    await _ensureLoaded();

    final result = _orders!
        .where((order) => order.userId == userId)
        .toList();

    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return result;
  }

  Future<MyOrder> confirmReceipt({
    required int orderId,
    int userId = 101,
  }) async {
    await _ensureLoaded();

    final index = _orders!.indexWhere(
          (order) => order.id == orderId && order.userId == userId,
    );

    if (index == -1) {
      throw Exception('Order not found');
    }

    final order = _orders![index];

    if (order.status != 'shipped') {
      throw Exception('Only shipped orders can be received');
    }

    final updatedOrder = order.copyWith(
      status: 'received',
      updatedAt: DateTime.now(),
    );

    _orders![index] = updatedOrder;

    return updatedOrder;
  }
}