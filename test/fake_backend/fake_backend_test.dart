import 'dart:convert';

import 'package:financeassignment/fake_backend/fake_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';

void main() {
  late DateTime today;
  late Client client;

  setUp(() {
    today = DateTime.utc(2026, 12, 15);
    final backend = FakeBackend(now: () => today, delay: Duration.zero);
    client = MockClient(backend.handle);
  });

  Future<int> topUp(int amountInFils, {required String key}) async {
    final response = await client.post(
      Uri.parse('https://fake.api/top-ups'),
      headers: {'Idempotency-Key': key},
      body: jsonEncode({'beneficiaryId': '1', 'amountInFils': amountInFils}),
    );
    return response.statusCode;
  }

  Future<int> balance() async {
    final response = await client.get(Uri.parse('https://fake.api/account'));
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return body['balanceInFils'] as int;
  }

  test('takes the amount and the AED 3 fee from the balance', () async {
    expect(await topUp(5000, key: 'a'), 201);
    expect(await balance(), 85000 - 5300);
  });

  test('charges once when the same key is sent twice', () async {
    expect(await topUp(5000, key: 'a'), 201);
    expect(await topUp(5000, key: 'a'), 200);
    expect(await balance(), 85000 - 5300);
  });

  test('starts the monthly limit again in a new month', () async {
    // Mum starts with AED 120 used, so AED 420 after these three.
    for (final key in ['a', 'b', 'c']) {
      expect(await topUp(10000, key: key), 201);
    }
    expect(await topUp(10000, key: 'd'), 422);

    today = DateTime.utc(2027, 1, 1);
    expect(await topUp(10000, key: 'e'), 201);
  });
}
