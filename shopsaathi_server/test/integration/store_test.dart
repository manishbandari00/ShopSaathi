import 'dart:convert';
import 'package:test/test.dart';
import 'package:serverpod_test/serverpod_test.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Shop isolation', (builder, endpoints) {
    test('owner purchase, replay, second shop and access control', () async {
      final a = builder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('shop-a', {}),
      );
      final b = builder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('shop-b', {}),
      );
      await expectLater(endpoints.store.load(builder), throwsA(anything));
      final v = jsonDecode(await endpoints.store.load(a))['revision'] as int;
      final request = jsonEncode({
        'type': 'confirm',
        'bill': {
          'id': 'abc',
          'in': false,
          'who': 'Ramesh',
          'paid': '5',
          'rows': [
            {'name': 'Maggi', 'qty': '1', 'price': '15'},
          ],
        },
      });
      final result = jsonDecode(await endpoints.store.submit(a, v, request));
      expect(result['data']['ledger']['Ramesh'], 1000);
      expect(
        jsonDecode(await endpoints.store.submit(a, v, request))['conflict'],
        true,
      );
      expect(
        jsonDecode(await endpoints.store.load(a))['data']['stock']['Maggi'],
        6,
      );
      expect(
        jsonDecode(await endpoints.store.load(b))['data']['stock']['Maggi'],
        7,
      );
    });
  });
}
