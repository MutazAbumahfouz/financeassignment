import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:http/http.dart';

class ApiClient {
  const ApiClient({
    required this._client,
    required this._baseUrl,
    this._timeout = const Duration(seconds: 15),
  });

  final Client _client;
  final Uri _baseUrl;
  final Duration _timeout;

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> post(
    String path, {
    required Map<String, Object> body,
    Map<String, String> headers = const {},
  }) => _send('POST', path, body: body, headers: headers);

  Future<dynamic> patch(String path, {required Map<String, Object> body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, Object>? body,
    Map<String, String> headers = const {},
  }) async {
    final request = Request(method, _baseUrl.resolve(path))
      ..headers.addAll(headers);
    if (body != null) {
      request.headers['content-type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final Response response;
    try {
      response = await _client
          .send(request)
          .then(Response.fromStream)
          .timeout(_timeout);
    } on SocketException {
      throw const OfflineException();
    } on TimeoutException {
      throw const NoResponseException();
    } on ClientException {
      throw const NoResponseException();
    }

    return _read(response);
  }

  dynamic _read(Response response) {
    final statusCode = response.statusCode;
    if (statusCode >= 500) throw const ServerException();

    try {
      final body = jsonDecode(response.body);
      if (statusCode >= 200 && statusCode < 300) return body;
      throw RejectedException((body as Map)['message'] as String);
    } on FormatException {
      throw const ServerException();
    }
  }
}
