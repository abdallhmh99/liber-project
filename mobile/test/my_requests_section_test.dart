import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/borrow_order.dart';
import 'package:mobile/screens/home_page.dart';
import 'package:mobile/services/local_json.dart';
import 'package:mobile/services/order_service.dart';
import 'package:mobile/widgets/my_requests_section.dart';
import 'package:mobile/widgets/request_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<BorrowOrder> orders;
  late BorrowOrder reversedItems;

  setUpAll(() async {
    orders = await OrderService().fetchMyOrders(101);
    final data = await LocalJson.readObject(ApiConfig.orders);
    final row = (data['orders'] as List).first as Map<String, dynamic>;
    final items = (row['items'] as List).reversed.toList();
    items.last['book']['translations']['en']['thumbnail_url'] = 'missing.webp';
    reversedItems = BorrowOrder.fromJson({...row, 'items': items});
  });

  Widget section(Future<List<BorrowOrder>> Function() loadOrders) =>
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: MyRequestsSection(loadOrders: loadOrders),
          ),
        ),
      );

  testWidgets('Home shows the latest fixture request and its own book dates', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    // Asset reads run outside the test's fake clock.
    for (
      var i = 0;
      i < 20 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    final card = find.byType(RequestCard);
    expect(card, findsOneWidget);
    expect(tester.widget<RequestCard>(card).order.id, 104);
    expect(find.text('Preparing'), findsOneWidget);
    expect(find.textContaining('Alice’s Adventures'), findsOneWidget);
    expect(find.textContaining('Dec 31'), findsOneWidget);
    expect(find.textContaining('+1'), findsOneWidget);
    expect(find.text('The Secret Garden'), findsNothing);
    expect(find.text('On the Way'), findsNothing);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('Request details'), findsOneWidget);
    expect(find.text('The Secret Garden'), findsOneWidget);
    expect(find.textContaining('Dec 31, 2026'), findsOneWidget);
    expect(find.textContaining('Jan 7, 2027'), findsOneWidget);
    expect(find.textContaining('Qty: 2'), findsOneWidget);
    expect(find.text('Request #103'), findsNothing);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(card, findsOneWidget);
  });

  testWidgets(
    'See All includes every request newest first, even if input is reversed',
    (tester) async {
      final reversed = orders.reversed.toList();
      await tester.pumpWidget(section(() async => reversed));
      await tester.pumpAndSettle();
      expect(
        tester.widget<RequestCard>(find.byType(RequestCard)).order.id,
        104,
      );
      await tester.tap(find.text('See All'));
      await tester.pumpAndSettle();
      final list = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(RequestCard),
      );
      Iterable<int> visibleIds() =>
          tester.widgetList<RequestCard>(list).map((card) => card.order.id);
      final seen = visibleIds().toSet();
      expect(find.text('On the Way'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -420));
      await tester.pumpAndSettle();
      seen.addAll(visibleIds());
      expect(seen.toList(), [104, 103, 102, 101]);
      expect(find.text('Request #101'), findsOneWidget);
      expect(find.text('Received'), findsNWidgets(2));
      expect(reversed.first.id, 101);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(find.byType(RequestCard), findsOneWidget);
    },
  );

  testWidgets(
    'the soonest book keeps its title and date when its cover is missing',
    (tester) async {
      await tester.pumpWidget(section(() async => [reversedItems]));
      await tester.pumpAndSettle();
      expect(find.textContaining('Alice’s Adventures'), findsOneWidget);
      expect(find.textContaining('Dec 31'), findsOneWidget);
      expect(reversedItems.items.first.bookId, isNot(1));
      expect(find.byIcon(Icons.menu_book), findsOneWidget);
    },
  );

  testWidgets(
    'loading, retry and empty results never display another request',
    (tester) async {
      final first = Completer<List<BorrowOrder>>();
      var attempts = 0;
      await tester.pumpWidget(
        section(() async {
          if (++attempts == 1) return first.future;
          return [];
        }),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      first.completeError(StateError('fixture unavailable'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Retry'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('No requests yet'), findsOneWidget);
      expect(find.text('See All'), findsNothing);
      expect(find.byType(RequestCard), findsNothing);
    },
  );

  testWidgets(
    'changing borrower clears previous data while the new request loads',
    (tester) async {
      await tester.pumpWidget(section(() async => orders));
      await tester.pumpAndSettle();
      final next = Completer<List<BorrowOrder>>();
      await tester.pumpWidget(section(() => next.future));
      expect(find.byType(RequestCard), findsNothing);
      next.complete([]);
      await tester.pumpAndSettle();
      expect(find.text('No requests yet'), findsOneWidget);
    },
  );

  testWidgets(
    'a narrow layout fits long titles and shipped status at large text size',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        section(() async => [orders.singleWhere((o) => o.id == 103)]),
      );
      await tester.pumpAndSettle();
      expect(find.text('On the Way'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('See All'));
      await tester.pumpAndSettle();
      expect(find.text('Request #103'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Empty requests allow a temporary status preview', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(section(() async => []));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview details'));
    await tester.pumpAndSettle();
    expect(find.text('Request details'), findsOneWidget);
    expect(find.text('Return date'), findsOneWidget);
    final status = find.byType(DropdownButtonFormField<String>);
    await tester.tap(status);
    await tester.pumpAndSettle();
    for (final label in ['Preparing', 'Shipped', 'Received']) {
      expect(find.text(label).last, findsOneWidget);
    }
    await tester.tap(find.text('Shipped').last);
    await tester.pumpAndSettle();
    expect(tester.state<FormFieldState<String>>(status).value, 'Shipped');
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('No requests yet'), findsOneWidget);
    await tester.tap(find.text('Preview details'));
    await tester.pumpAndSettle();
    expect(tester.state<FormFieldState<String>>(status).value, isNull);
  });
}
