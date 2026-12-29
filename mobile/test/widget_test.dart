import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';
import 'package:mobile/screens/home_page.dart';
import 'package:mobile/services/auth_service.dart';

void main() {
  testWidgets('Register, log out and sign back in with the new account', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> tap(String label) async {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tap('Create Library Card');
    final fields = find.byType(TextField);
    const values = [
      'Reader',
      '0912345678',
      'reader@example.com',
      'sample123',
      'sample123',
    ];
    for (var i = 0; i < values.length; i++) {
      await tester.enterText(fields.at(i), values[i]);
    }
    await tap('Create Account');
    expect(find.byType(HomePage), findsOneWidget);
    expect(AuthService.shared.getCurrentUser()?.emailAddress, values[2]);
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tap('Logout');
    expect(AuthService.shared.isLoggedIn, isFalse);
    await tester.enterText(fields.first, values[1]);
    await tester.enterText(fields.last, values[3]);
    await tap('Enter Library');
    expect(find.byType(HomePage), findsOneWidget);
    expect(AuthService.shared.isLoggedIn, isTrue);
  });
}
