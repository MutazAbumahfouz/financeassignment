import 'dart:async';
import 'dart:io';

import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';

void main() {
  ApiClient clientThat(Future<Response> Function(Request) handler) => ApiClient(
    client: MockClient(handler),
    baseUrl: Uri.parse('https://fake.api/'),
    timeout: const Duration(milliseconds: 10),
  );

  test('returns the decoded JSON when the request works', () async {
    final api = clientThat((_) async => Response('{"balanceInFils": 5}', 200));
    expect(await api.get('account'), {'balanceInFils': 5});
  });

  test('throws RejectedException with the reason on 422', () {
    final api = clientThat((_) async => Response('{"message": "No"}', 422));
    expect(
      api.get('account'),
      throwsA(
        isA<RejectedException>().having((e) => e.message, 'message', 'No'),
      ),
    );
  });

  test('throws ServerException on 500', () {
    final api = clientThat((_) async => Response('oops', 500));
    expect(api.get('account'), throwsA(isA<ServerException>()));
  });

  test('throws OfflineException when there is no connection', () {
    final api = clientThat((_) => throw const SocketException('offline'));
    expect(api.get('account'), throwsA(isA<OfflineException>()));
  });

  test('throws NoResponseException when no answer comes in time', () {
    final api = clientThat((_) => Completer<Response>().future);
    expect(api.get('account'), throwsA(isA<NoResponseException>()));
  });
}
