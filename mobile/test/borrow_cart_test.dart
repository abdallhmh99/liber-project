import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/screens/borrow_cart_page.dart';
import 'package:mobile/screens/home_page.dart';
import 'package:mobile/screens/login_page.dart';
import 'package:mobile/widgets/primary_button.dart';

Future<void> start(WidgetTester tester, Widget page, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  // Home can keep animating its loading indicator while a menu opens.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('Dates stay independent and Checkout only previews the request', (
    tester,
  ) async {
    await start(tester, const BorrowCartPage(), const Size(390, 844));
    expect(find.text('Empty cart'), findsOneWidget);
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNull,
    );
    await tap(tester, find.text('Preview layout'));
    expect(find.text('Select date'), findsNWidgets(2));
    await tap(tester, find.text('Select date').first);
    await tap(tester, find.text('OK'));
    expect(find.text('Select date'), findsOneWidget);
    await tap(tester, find.text('Select date'));
    await tap(tester, find.text('Cancel'));
    expect(find.text('Select date'), findsOneWidget);
    await tap(tester, find.text('Proceed to Checkout'));
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Not selected'), findsOneWidget);
    final today = MaterialLocalizations.of(
      tester.element(find.text('Checkout')),
    ).formatMediumDate(DateTime.now());
    expect(find.text(today), findsOneWidget);
    expect(find.text('Delivery address'), findsOneWidget);
    expect(find.text('Payment reference'), findsOneWidget);
    await tap(tester, find.byType(DropdownButtonFormField<String>));
    await tap(tester, find.text('Bank transfer').last);
    await tap(tester, find.text('Confirm Request'));
    expect(
      find.text('No request was sent and no payment was made.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Close'));
    await tap(tester, find.byType(BackButton));
    expect(find.text('Select date'), findsOneWidget);
    await tap(tester, find.text('Hide preview'));
    await tap(tester, find.text('Preview layout'));
    expect(find.text('Select date'), findsNWidgets(2));
  });

  testWidgets('Small phones can open the cart and return to Home', (
    tester,
  ) async {
    await start(tester, const HomePage(), const Size(320, 640));
    await tap(tester, find.byTooltip('Borrow Cart'));
    expect(find.byType(BorrowCartPage), findsOneWidget);
    await tap(tester, find.text('Preview layout'));
    await tap(tester, find.text('Proceed to Checkout'));
    await tap(tester, find.text('Confirm Request'));
    await tap(tester, find.text('Close'));
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Add more books'));
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Account menu opens login and lets the presenter return', (
    tester,
  ) async {
    await start(tester, const HomePage(), const Size(360, 740));
    await tap(tester, find.byTooltip('Account'));
    await tap(tester, find.text('Logout'));
    expect(find.byType(LoginPage), findsOneWidget);
    await tap(tester, find.text('Preview Library'));
    expect(find.byType(HomePage), findsOneWidget);
  });
}
