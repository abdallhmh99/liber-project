import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/models/borrow_order_item.dart';
import 'package:mobile/services/local_json.dart';

class OrderService {
  List<BorrowOrder> orders = [];
  List<BorrowOrder> userOrder = [];
  List<BorrowOrder> recentOrders = [];

  Future<List<BorrowOrder>> fetchOrders() async {
    final data = await LocalJson.readList(ApiConfig.orders);

    orders = data
        .map((order) => BorrowOrder.fromJson(order as Map<String, dynamic>))
        .toList();

    return orders;
  }

  Future<List<BorrowOrder>> fetchMyOrders(int id) async {
    if (orders.isEmpty) {
      fetchOrders();
    }

    for (var order in orders) {
      if (order.userId == id) {
        userOrder.add(order);
      }
    }
    return userOrder;
  }

  Future<List<BorrowOrder>> fetchRecentOrders(int id) async {
    if (userOrder.isEmpty) {
      fetchMyOrders(id);
    }

    recentOrders = List.of(userOrder)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return recentOrders.take(3).toList();
  }

  Future<BorrowOrder> fetchOrderDetails(int idUser, int idOrder) async {
    if (userOrder.isEmpty) {
      fetchMyOrders(idUser);
    }

    for (var order in userOrder) {
      if (order.id == idOrder) {
        return order;
      }
    }

    throw Exception('order not found');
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

    orders.add(order);
    String orderJson = jsonEncode(orders);
    return orderJson;
  }

  Future<void> updateOrderStatus(
    int OrderId,
    int userId, [
    String? borrowerHomeAddress,
    String? paymentInfo,
    String? status,
    String? paymentStatus,
    List<BorrowOrderItem>? items,
  ]) async {
    final users = LocalJson.readObject(ApiConfig.users);

    if (userOrder.isEmpty) {
      fetchMyOrders(userId);
    }

    for (var order in userOrder) {
      if (order.id == OrderId) {}
    }
  }
}
