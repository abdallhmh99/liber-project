import 'package:mobile/models/auth_response.dart';
import 'package:mobile/services/local_json.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const phone = '0911111111';
  const password = 'secret';
  Future<AuthResponse> register(
    AuthService service, {
    String number = phone,
    String pass = password,
  }) => service.register(name: 'مستخدم جديد', phone: number, password: pass);

  Matcher fieldError(String field) => throwsA(
    isA<ApiError>()
        .having((e) => e.statusCode, 'status', 422)
        .having((e) => e.errors?[field], field, isNotEmpty),
  );

  test('register starts a session and permits login after logout', () async {
    final service = AuthService();
    final response = await register(service, number: ' 0911111111 ');
    expect(response.message, 'registered successfully');
    expect(response.token, 'MOCK_ONLY_NOT_A_VALID_TOKEN');
    expect(response.user.id, 102);
    expect(response.user.name, 'مستخدم جديد');
    expect(response.user.phone, phone);
    expect(response.user.role, 'borrower');
    expect(response.user.locale, 'en');
    expect(response.user.toJson().containsKey('password'), isFalse);
    expect(response.user.toJson().values, isNot(contains(password)));
    expect(service.getCurrentUser(), response.user);
    service.logout();
    await expectLater(service.login(phone, 'wrong'), fieldError('password'));
    expect(service.isLoggedIn, isFalse);
    final login = await service.login(' 0911111111 ', password);
    expect(login.user.id, response.user.id);
    expect(service.getCurrentUser()?.id, response.user.id);
    await expectLater(
      AuthService().login(phone, password),
      fieldError('phone'),
    );
  });

  test('duplicate registrations preserve seeded and new credentials', () async {
    final service = AuthService();
    await expectLater(
      register(service, number: ' 0900000000 '),
      fieldError('phone'),
    );
    expect((await service.login('0900000000', '123456')).user.id, 101);
    final original = await register(service);
    await expectLater(
      register(service, number: ' 0911111111 ', pass: 'another'),
      fieldError('phone'),
    );
    expect((await service.login(phone, password)).user.id, original.user.id);
  });

  test('only one concurrent registration wins for the same phone', () async {
    final service = AuthService();
    Future<int> attempt() async {
      try {
        await register(service);
        return 201;
      } on ApiError catch (error) {
        expect(error.errors?['phone'], isNotEmpty);
        return error.statusCode!;
      }
    }

    expect(
      await Future.wait([attempt(), attempt()]),
      unorderedEquals([201, 422]),
    );
    expect((await service.login(phone, password)).user.id, 102);
  });

  test(
    'concurrent accounts survive initialization and session expiry',
    () async {
      final service = AuthService(sessionDuration: Duration.zero);
      final accounts = await Future.wait([
        register(service),
        register(service, number: '0922222222'),
      ]);
      expect(accounts.map((r) => r.user.id), unorderedEquals([102, 103]));
      for (final account in accounts) {
        expect(service.isLoggedIn, isFalse);
        expect(
          (await service.login(account.user.phone, password)).user.id,
          account.user.id,
        );
      }
    },
  );

  test('validates fields before allocating an account', () async {
    final service = AuthService();
    await expectLater(register(service, pass: '12345'), fieldError('password'));
    await expectLater(service.login(phone, '12345'), fieldError('phone'));
    await expectLater(register(service, number: '  '), fieldError('phone'));
    await expectLater(register(service, number: '1' * 21), fieldError('phone'));
    await expectLater(
      service.register(
        name: ' ',
        phone: phone,
        password: password,
        locale: 'fr',
        paymentInfo: 'x' * 256,
        borrowerHomeAddress: 'y' * 256,
      ),
      throwsA(
        isA<ApiError>().having(
          (e) => e.errors?.keys,
          'fields',
          containsAll([
            'name',
            'locale',
            'payment_info',
            'borrower_home_address',
          ]),
        ),
      ),
    );
    final response = await service.register(
      name: 'مستخدم جديد',
      phone: phone,
      password: '123456',
      locale: 'ar',
      borrowerHomeAddress: 'عنوان تجريبي',
      paymentInfo: 'الدفع عند التسليم',
    );
    expect(response.user.id, 102);
    expect(response.user.locale, 'ar');
    expect(response.user.borrowerHomeAddress, 'عنوان تجريبي');
    expect(response.user.paymentInfo, 'الدفع عند التسليم');
  });

  test(
    'failed response preserves session and allows same phone retry',
    () async {
      var fail = false;
      final service = AuthService(
        readResponse: (path) async {
          if (fail) throw const FormatException('Unavailable response');
          return LocalJson.readObject(path);
        },
      );
      final original = await service.login('0900000000', '123456');
      fail = true;
      await expectLater(register(service), throwsFormatException);
      expect(service.getCurrentUser(), original.user);
      fail = false;
      expect((await register(service)).user.id, 102);
    },
  );

  test('login returns the matching user and mock token', () async {
    final service = AuthService();

    final response = await service.login('0900000000', '123456');

    expect(response.user.id, 101);
    expect(response.token, 'MOCK_ONLY_NOT_A_VALID_TOKEN');
    expect(service.isLoggedIn, isTrue);
    expect(service.getCurrentUser()?.id, 101);
  });

  test('login reports unknown phone and wrong password', () async {
    final service = AuthService();

    await expectLater(
      service.login('0999999999', '123456'),
      throwsA(
        isA<ApiError>().having(
          (error) => error.errors?['phone']?.first,
          'phone error',
          'there is not any user with this phone number.',
        ),
      ),
    );

    await expectLater(
      service.login('0900000000', 'wrong'),
      throwsA(
        isA<ApiError>().having(
          (error) => error.errors?['password']?.first,
          'password error',
          'incorrect password.',
        ),
      ),
    );
  });

  test('logout clears the current session', () async {
    final service = AuthService();
    await service.login('0900000000', '123456');

    service.logout();

    expect(service.isLoggedIn, isFalse);
    expect(service.getCurrentUser(), isNull);
  });

  test('expired session clears the current user', () async {
    final service = AuthService(sessionDuration: Duration.zero);
    await service.login('0900000000', '123456');

    expect(service.isLoggedIn, isFalse);
    expect(service.getCurrentUser(), isNull);
  });
}
