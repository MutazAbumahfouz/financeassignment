import 'package:financeassignment/app.dart';
import 'package:financeassignment/core/network/api_client.dart';
import 'package:financeassignment/core/network/cached_api.dart';
import 'package:financeassignment/fake_backend/fake_backend.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final backend = FakeBackend(
    isOffline: const bool.fromEnvironment('OFFLINE'),
    isVerified: const bool.fromEnvironment('VERIFIED'),
  );
  final apiClient = ApiClient(
    // For a real server, use Client() here and change the baseUrl.
    client: MockClient(backend.handle),
    baseUrl: Uri.parse('https://fake.api/'),
  );
  final cachedApi = CachedApi(
    apiClient: apiClient,
    preferences: await SharedPreferences.getInstance(),
  );

  runApp(MyApp(apiClient: apiClient, cachedApi: cachedApi));
}
