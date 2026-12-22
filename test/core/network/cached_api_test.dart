import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/core/network/api_client.dart';
import 'package:financeassignment/core/network/cached_api.dart';
import 'package:financeassignment/fake_backend/fake_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<CachedApi> createApi({required bool isOffline}) async {
    final backend = FakeBackend(delay: Duration.zero, isOffline: isOffline);
    return CachedApi(
      apiClient: ApiClient(
        client: MockClient(backend.handle),
        baseUrl: Uri.parse('https://fake.api/'),
      ),
      preferences: await SharedPreferences.getInstance(),
    );
  }

  test('returns the saved answer when offline', () async {
    final online = await (await createApi(isOffline: false)).get('account');
    final offline = await (await createApi(isOffline: true)).get('account');

    expect(online.isFromCache, isFalse);
    expect(offline.isFromCache, isTrue);
    expect(offline.data, online.data);
  });

  test('throws when offline and nothing was saved', () async {
    final api = await createApi(isOffline: true);
    expect(api.get('account'), throwsA(isA<OfflineException>()));
  });
}
