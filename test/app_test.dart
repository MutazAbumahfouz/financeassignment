import 'package:financeassignment/app.dart';
import 'package:financeassignment/core/network/api_client.dart';
import 'package:financeassignment/core/network/cached_api.dart';
import 'package:financeassignment/fake_backend/fake_backend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> openApp(WidgetTester tester, {bool isOffline = false}) async {
    final backend = FakeBackend(delay: Duration.zero, isOffline: isOffline);
    final apiClient = ApiClient(
      client: MockClient(backend.handle),
      baseUrl: Uri.parse('https://fake.api/'),
    );
    final cachedApi = CachedApi(
      apiClient: apiClient,
      preferences: await SharedPreferences.getInstance(),
    );
    await tester.pumpWidget(
      MyApp(key: UniqueKey(), apiClient: apiClient, cachedApi: cachedApi),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a top-up lowers the balance by the amount and the fee', (
    tester,
  ) async {
    await openApp(tester);
    expect(find.text('AED 850'), findsOneWidget);

    await tester.tap(find.text('Top up').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('AED 50'));
    await tester.pumpAndSettle();
    expect(find.text('AED 53'), findsOneWidget);

    await tester.tap(find.text('Confirm top-up'));
    await tester.pumpAndSettle();
    expect(find.text('AED 50 sent to Mum'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('AED 797'), findsOneWidget);
    expect(find.text('AED 170 of AED 500 this month'), findsOneWidget);
  });

  testWidgets('offline shows the saved data and turns top-up off', (
    tester,
  ) async {
    await openApp(tester);
    await openApp(tester, isOffline: true);

    expect(find.text('Last saved balance'), findsOneWidget);
    expect(find.text('Mum'), findsOneWidget);

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Top up').first,
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('offline without saved data offers a retry', (tester) async {
    await openApp(tester, isOffline: true);
    expect(find.text('Try again'), findsOneWidget);
  });
}
