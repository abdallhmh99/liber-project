import 'dart:convert';

import 'package:mobile/models/cart_item.dart';
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/models/borrow_order_item.dart';
import 'package:mobile/services/local_json.dart';

enum WalletTopUpMethod {
  shamCash('Sham Cash'),
  alHaram('Al Haram');

  const WalletTopUpMethod(this.label);
  final String label;
}

class WalletTopUp {
  const WalletTopUp({
    required this.id,
    required this.userId,
    required this.amount,
    required this.method,
    required this.reference,
    this.confirmedAt,
  });

  final int id;
  final int userId;
  final int amount;
  final WalletTopUpMethod method;
  final String reference;
  final DateTime? confirmedAt;
}

class OrderService {
  final _balances = <int, int>{};
  final _charges = <int, int>{};
  final _unpaid = <int, int>{};
  final _topUps = <WalletTopUp>[];

  int balanceFor(int userId) => _balances[userId] ?? 0;

  List<WalletTopUp> topUpsFor(int userId) =>
      _topUps.where((entry) => entry.userId == userId).toList();

  List<BorrowOrder> walletOrdersFor(int userId) => orders
      .where(
        (order) => order.userId == userId && _charges.containsKey(order.id),
      )
      .toList();

  int amountDue(int orderId) => _unpaid[orderId] ?? 0;

  static int parseAmount(String input) {
    var normalized = input.trim().replaceAll('٫', '.');
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (var digit = 0; digit < arabicDigits.length; digit++) {
      normalized = normalized.replaceAll(arabicDigits[digit], digit.toString());
    }
    final parts = normalized.split('.');
    if (!RegExp(r'^\d{1,12}(\.\d{1,2})?$').hasMatch(normalized)) {
      throw const FormatException(
        'Enter an amount with up to two decimal places.',
      );
    }
    return int.parse(parts.first) * 100 +
        (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
  }

  static String formatAmount(int cents) {
    final value = cents.abs();
    return '${cents < 0 ? '-' : ''}${value ~/ 100}.'
        '${(value % 100).toString().padLeft(2, '0')}';
  }

  static int cartTotal(List<CartItem> cart) => cart.fold(
    0,
    (total, item) => total + parseAmount(item.book.price) * item.quantity,
  );

  Future<int> resolveUserId(int? userId) async =>
      userId ?? (await LocalJson.readObject(ApiConfig.users))['id'] as int;

  void approveOrder(int userId, int orderId) {
    final index = orders.indexWhere(
      (order) => order.userId == userId && order.id == orderId,
    );
    final charge = _charges[orderId];
    if (index < 0 || charge == null) {
      throw StateError('Wallet order not found.');
    }
    final order = orders[index];
    if (order.status != 'pending_approval') return;

    final balance = balanceFor(userId);
    final available = balance > 0 ? balance : 0;
    final remaining = charge > available ? charge - available : 0;
    _balances[userId] = balance - charge;
    if (remaining > 0) _unpaid[orderId] = remaining;
    _replaceOrder(
      index,
      status: 'preparing',
      paymentStatus: remaining == 0 ? 'paid' : 'unpaid',
    );
  }

  void requestTopUp({
    required int userId,
    required int amount,
    required WalletTopUpMethod method,
    required String reference,
  }) {
    if (amount <= 0)
      throw const FormatException('Enter an amount greater than zero.');
    reference = reference.trim();
    if (reference.isEmpty || reference.length > 80) {
      throw const FormatException('Enter a valid transfer reference.');
    }
    final normalized = reference.toLowerCase();
    if (_topUps.any(
      (entry) =>
          entry.method == method && entry.reference.toLowerCase() == normalized,
    )) {
      throw const FormatException(
        'This reference is already registered for this transfer method.',
      );
    }

    _topUps.add(
      WalletTopUp(
        id: _topUps.length + 1,
        userId: userId,
        amount: amount,
        method: method,
        reference: reference,
      ),
    );
  }

  void confirmTopUp(int userId, int topUpId) {
    final index = _topUps.indexWhere(
      (entry) => entry.userId == userId && entry.id == topUpId,
    );
    if (index < 0) throw StateError('Top-up request not found.');
    final request = _topUps[index];
    if (request.confirmedAt != null) return;

    _creditWallet(userId, request.amount);
    _topUps[index] = WalletTopUp(
      id: request.id,
      userId: request.userId,
      amount: request.amount,
      method: request.method,
      reference: request.reference,
      confirmedAt: DateTime.now(),
    );
  }

  void _creditWallet(int userId, int amount) {
    final outstanding =
        walletOrdersFor(userId)
            .where((order) => _unpaid.containsKey(order.id))
            .toList()
          ..sort((a, b) {
            final time = a.createdAt.compareTo(b.createdAt);
            return time == 0 ? a.id.compareTo(b.id) : time;
          });

    var left = amount;
    for (final order in outstanding) {
      if (left == 0) break;
      final due = _unpaid[order.id]!;
      if (left < due) {
        _unpaid[order.id] = due - left;
        break;
      }
      left -= due;
      _unpaid.remove(order.id);
      _replaceOrder(
        orders.indexWhere((candidate) => candidate.id == order.id),
        paymentStatus: 'paid',
      );
    }
    _balances[userId] = balanceFor(userId) + amount;
  }

  void _replaceOrder(
    int index, {
    String? status,
    required String paymentStatus,
  }) {
    final order = orders[index];
    orders[index] = BorrowOrder(
      id: order.id,
      userId: order.userId,
      borrowerHomeAddress: order.borrowerHomeAddress,
      paymentInfo: order.paymentInfo,
      status: status ?? order.status,
      paymentStatus: paymentStatus,
      createdAt: order.createdAt,
      updatedAt: DateTime.now(),
      items: order.items,
    );
  }

  List<BorrowOrder> orders = [];
  List<BorrowOrder> userOrder = [];
  List<BorrowOrder> recentOrders = [];

  Future<List<BorrowOrder>> fetchOrders() async {
    final data = await LocalJson.read(ApiConfig.orders);
    final rows = data is List
        ? data
        : (data as Map<String, dynamic>)['orders'] as List;

    final sampleOrders = rows
        .map((order) => BorrowOrder.fromJson(order as Map<String, dynamic>))
        .toList();

    orders = {
      for (final order in [...sampleOrders, ...orders]) order.id: order,
    }.values.toList();
    return orders;
  }

  Future<List<BorrowOrder>> fetchMyOrders(int id) async {
    if (orders.isEmpty) await fetchOrders();
    userOrder = orders.where((order) => order.userId == id).toList();
    return userOrder;
  }

  Future<List<BorrowOrder>> fetchRecentOrders(int id) async {
    await fetchMyOrders(id);

    recentOrders = List.of(userOrder)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return recentOrders.take(3).toList();
  }

  Future<BorrowOrder> fetchOrderDetails(int idUser, int idOrder) async {
    await fetchMyOrders(idUser);

    for (var order in userOrder) {
      if (order.id == idOrder) {
        return order;
      }
    }

    throw Exception('order not found');
  }

  Future<BorrowOrder> submitBorrowRequest({
    required List<CartItem> cart,
    required String address,
    required String paymentInfo,
    int? userId,
  }) async {
    address = address.trim();
    if (address.isEmpty || address.runes.length > 255) {
      throw const FormatException('Enter an address up to 255 characters.');
    }
    if (cart.isEmpty) throw const FormatException('Your cart is empty.');

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final item in cart) {
      if (item.quantity < 1 || item.quantity > item.book.quantity) {
        throw FormatException('Check the quantity for ${item.book.title}.');
      }
      if (item.returnDate.isBefore(today)) {
        throw FormatException('Check the return date for ${item.book.title}.');
      }
    }

    final borrowerId = await resolveUserId(userId);
    final charge = cartTotal(cart);
    await fetchOrders();

    var orderId = 1;
    var itemId = 1;
    for (final order in orders) {
      if (order.id >= orderId) orderId = order.id + 1;
      for (final item in order.items) {
        if (item.id >= itemId) itemId = item.id + 1;
      }
    }

    await createOrder(
      orderId,
      borrowerId,
      address,
      paymentInfo,
      'pending_approval',
      'pending',
      [
        for (final item in cart)
          BorrowOrderItem(
            id: itemId++,
            borrowOrderId: orderId,
            bookId: item.book.id,
            quantity: item.quantity,
            book: item.book,
            returnDate: item.returnDate,
          ),
      ],
    );
    _charges[orderId] = charge;
    return orders.firstWhere((order) => order.id == orderId);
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
    if (userOrder.isEmpty) {
      fetchMyOrders(userId);
    }

    for (var order in userOrder) {
      if (order.id == OrderId) {}
    }
  }
}
