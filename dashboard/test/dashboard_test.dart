import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liber_dashboard/main.dart';

Future<void> start(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1280, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const LiberDashboard());
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String text) async {
  final target = find.text(text).first;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void expectDisabled(WidgetTester tester, String label) {
  final button = tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, label),
  );
  expect(button.onPressed, isNull);
}

void main() {
  testWidgets('Category menu sits beside search and stacks on narrow screens', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'View books');
    final category = find.byType(DropdownButtonFormField<String>);
    final search = find.byType(TextField);
    expect(
      tester.getTopLeft(category).dx,
      greaterThan(tester.getTopRight(search).dx),
    );
    await tester.tap(category);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adventure').last);
    await tester.pumpAndSettle();
    expect(find.text('Adventure').hitTestable(), findsOneWidget);
    expect(find.text('No books yet'), findsOneWidget);
    tester.view.physicalSize = const Size(360, 740);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(category).dy,
      greaterThan(tester.getBottomLeft(search).dy),
    );
  });

  testWidgets('Layout and navigation adapt to narrow screens', (tester) async {
    await start(tester);
    expect(find.text('—'), findsNWidgets(3));
    for (final width in [1440, 1082, 982, 940, 800, 728, 550, 390, 320]) {
      tester.view.physicalSize = Size(width.toDouble(), 820);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Width $width');
    }
    await tester.tap(find.byTooltip('Toggle navigation'));
    await tester.pumpAndSettle();
    await tap(tester, 'Books');
    await tap(tester, 'Preview details');
    expect(find.text('Book details'), findsOneWidget);
    await tap(tester, 'Close');
    await tap(tester, 'Add book');
    expectDisabled(tester, 'Save book');
    await tap(tester, 'Cancel');
  });

  testWidgets('Book fields are cleared when the form closes', (tester) async {
    await start(tester);
    await tap(tester, 'Add book');
    expect(find.byType(TextField), findsNWidgets(6));
    await tester.enterText(find.byType(TextField).first, 'Temporary text');
    expectDisabled(tester, 'Save book');
    await tap(tester, 'Cancel');
    await tap(tester, 'View books');
    await tap(tester, 'Add book');
    expect(find.text('Temporary text'), findsNothing);
    await tap(tester, 'Cancel');
    expect(find.text('No books yet'), findsOneWidget);
  });

  testWidgets('Enter cannot create a category', (tester) async {
    await start(tester);
    await tap(tester, 'Categories');
    await tester.enterText(find.byType(TextField), 'Temporary text');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expectDisabled(tester, 'Add category');
    expect(find.text('No categories yet'), findsOneWidget);
    await tap(tester, 'Dashboard');
    await tap(tester, 'Categories');
    expect(find.text('Temporary text'), findsNothing);
  });

  testWidgets('Preview request details without records or updates', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'View all');
    await tap(tester, 'Preview details');
    expect(find.text('Request details'), findsOneWidget);
    expectDisabled(tester, 'Save changes');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shipped').last);
    await tester.pumpAndSettle();
    expectDisabled(tester, 'Save changes');
    await tap(tester, 'Close');
    await tap(tester, 'Dashboard');
    await tap(tester, 'Manage requests');
    expect(find.text('No requests yet'), findsOneWidget);
  });

  testWidgets('Login and preview are reachable without credentials', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Sign out');
    expectDisabled(tester, 'Sign in');
    await tap(tester, 'Preview dashboard');
    expect(find.text('Overview'), findsOneWidget);
  });
}
