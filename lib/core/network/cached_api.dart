import 'dart:convert';

import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/core/network/api_client.dart';
import 'package:financeassignment/core/utils/fetched.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads data from the API and keeps a copy of the last answer, so the
/// app can still show something when the API can't be reached.
class CachedApi {
  const CachedApi({required this._apiClient, required this._preferences});

  final ApiClient _apiClient;
  final SharedPreferences _preferences;

  Future<Fetched<dynamic>> get(String path) async {
    try {
      final json = await _apiClient.get(path);
      await _preferences.setString(path, jsonEncode(json));
      return (data: json, isFromCache: false);

      // The server did answer, so don't hide it with old data.
    } on RejectedException {
      rethrow;
    } on AppException {
      final saved = _preferences.getString(path);
      if (saved == null) rethrow;
      return (data: jsonDecode(saved), isFromCache: true);
    }
  }
}
