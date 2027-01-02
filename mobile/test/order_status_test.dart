import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/models/borrow_order_item.dart';
import 'package:mobile/services/order_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OrderService service;
  setUp(() => service = OrderService());
  Matcher error(int code) =>
      throwsA(isA<ApiError>().having((e) => e.statusCode, 'status', code));

  test(
    'reads nested books and dates without inventing a return date',
    () async {
      expect(await service.fetchOrders(), hasLength(4));
      final order = await service.fetchOrderDetails(101, 103);
      expect(order.updatedAt, isNotNull);
      final item = order.items.first;
      expect(item.id, 1031);
      expect(item.book.id, 4);
      expect(item.returnDate, DateTime(2027, 1, 3));
      for (final date in [null, '2027-02-30', 'invalid']) {
        expect(
          () => BorrowOrderItem.fromJson({'return_date': date}),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'first call confirms receipt across all views in this instance',
    () async {
      await service.updateOrderStatus(103, 101, 'received');
      final current = await service.fetchOrderDetails(101, 103);
      final original = await OrderService().fetchOrderDetails(101, 103);
      expect(original.status, 'shipped');
      expect(current.status, 'received');
      expect(current.updatedAt, isNotNull);
      expect(current.updatedAt, isNot(original.updatedAt));
      expect(
        current.toJson()
          ..remove('updated_at')
          ..remove('status'),
        original.toJson()
          ..remove('updated_at')
          ..remove('status'),
      );
      expect(
        current.items.first.book.quantity,
        original.items.first.book.quantity,
      );
      final recent = await service.fetchRecentOrders(101);
      expect(recent.map((o) => o.id), [104, 103, 102]);
      expect(recent[1].status, 'received');
      for (final list in [
        await service.fetchOrders(),
        await service.fetchMyOrders(101),
      ]) {
        expect(list.singleWhere((o) => o.id == 103).status, 'received');
      }
    },
  );

  test('concurrent confirmations and retries keep the first receipt', () async {
    await Future.wait([
      service.updateOrderStatus(103, 101, 'received'),
      service.updateOrderStatus(103, 101, 'received'),
    ]);
    final first = await service.fetchOrderDetails(101, 103);
    expect(first.status, 'received');
    await service.updateOrderStatus(103, 101, 'received');
    expect(
      (await service.fetchOrderDetails(101, 103)).updatedAt,
      first.updatedAt,
    );
    expect(await service.fetchOrders(), hasLength(4));
    final received = await service.fetchOrderDetails(101, 102);
    await service.updateOrderStatus(102, 101, 'received');
    expect(
      (await service.fetchOrderDetails(101, 102)).updatedAt,
      received.updatedAt,
    );
  });

  test('rejects invalid transitions and isolates borrowers', () async {
    final before = await service.fetchMyOrders(101);
    expect(await service.fetchRecentOrders(202), isEmpty);
    await expectLater(service.fetchOrderDetails(202, 103), error(404));
    await expectLater(
      service.updateOrderStatus(103, 202, 'received'),
      error(404),
    );
    await expectLater(
      service.updateOrderStatus(999, 101, 'received'),
      error(404),
    );
    await expectLater(
      service.updateOrderStatus(104, 101, 'received'),
      error(409),
    );
    await expectLater(
      service.updateOrderStatus(103, 101, 'preparing'),
      error(422),
    );
    expect(await service.fetchMyOrders(101), before);
    expect(before, hasLength(4));
  });

  test('creation before reading preserves both accounts', () async {
    final items = (await OrderService().fetchOrderDetails(101, 103)).items;
    await service.createOrder(
      105,
      202,
      'address',
      'cash',
      'preparing',
      'unpaid',
      items,
    );
    expect(await service.fetchOrders(), hasLength(5));
    expect(await service.fetchMyOrders(101), hasLength(4));
    expect((await service.fetchMyOrders(202)).single.id, 105);
    expect(await service.fetchOrders(), hasLength(5));
  });
}
