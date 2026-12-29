import 'dart:convert';

import 'package:mobile/models/api_error.dart';
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/models/borrow_order_item.dart';
import 'package:mobile/services/local_json.dart';

class OrderService {
  final List<BorrowOrder> _orders = [];
  Future<void>? _loading;

  Future<void> _ensureLoaded() => _loading ??= _loadOrders();

  Future<void> _loadOrders() async {
    try {
      final data = await LocalJson.readObject(ApiConfig.orders);
      final rows = data['orders'] as List;
      final parsed = rows
          .map((row) => BorrowOrder.fromJson(row as Map<String, dynamic>))
          .toList();
      _orders.addAll(parsed);
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  Future<List<BorrowOrder>> fetchOrders() async {
    await _ensureLoaded();
    return List.of(_orders);
  }

  Future<List<BorrowOrder>> fetchMyOrders(int id) async {
    await _ensureLoaded();
    return _orders.where((order) => order.userId == id).toList();
  }

  Future<List<BorrowOrder>> fetchRecentOrders(int id) async {
    final orders = await fetchMyOrders(id);
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders.take(3).toList();
  }

  int _orderIndex(int userId, int orderId) {
    final index = _orders.indexWhere(
      (order) => order.userId == userId && order.id == orderId,
    );
    if (index < 0) {
      throw ApiError(statusCode: 404, message: 'Order not found.');
    }
    return index;
  }

  Future<BorrowOrder> fetchOrderDetails(int idUser, int idOrder) async {
    await _ensureLoaded();
    return _orders[_orderIndex(idUser, idOrder)];
  }

  Future<String> createOrder(
    int id,
    int userId,
    String borrowerHomeAddress,
    String paymentInfo,
    String status,
    String paymentStatus,
    List<BorrowOrderItem> items,
  ) async {
    await _ensureLoaded();
    final order = BorrowOrder(
      id: id,
      userId: userId,
      borrowerHomeAddress: borrowerHomeAddress,
      paymentInfo: paymentInfo,
      status: status,
      paymentStatus: paymentStatus,
      createdAt: DateTime.now(),
      items: items,
    );

    _orders.add(order);
    String orderJson = jsonEncode(_orders);
    return orderJson;
  }

  Future<void> updateOrderStatus(int orderId, int userId, String status) async {
    await _ensureLoaded();
    final index = _orderIndex(userId, orderId);
    final order = _orders[index];
    if (status != 'received') {
      throw ApiError(
        statusCode: 422,
        message: 'Borrowers can only confirm receipt.',
      );
    }
    if (order.status == status) return;
    if (order.status != 'shipped') {
      throw ApiError(statusCode: 409, message: 'Order has not been shipped.');
    }

    _orders[index] = BorrowOrder(
      id: order.id,
      userId: order.userId,
      borrowerHomeAddress: order.borrowerHomeAddress,
      paymentInfo: order.paymentInfo,
      status: status,
      paymentStatus: order.paymentStatus,
      createdAt: order.createdAt,
      updatedAt: DateTime.now().toUtc(),
      items: order.items,
    );
  }
}
