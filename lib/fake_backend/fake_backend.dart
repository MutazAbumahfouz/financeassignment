import 'dart:convert';
import 'dart:io';

import 'package:financeassignment/features/top_up/domain/entities/top_up_limits.dart';
import 'package:http/http.dart';

typedef _Transaction = ({String phoneNumber, int amountInFils, DateTime date});

/// Works instead of the real server, Data is lost when the app restarts.
class FakeBackend {
  FakeBackend({
    this._now = DateTime.now,
    this._delay = const Duration(milliseconds: 600),
    this._isOffline = false,
    this._isVerified = false,
  }) {
    _transactions.addAll([
      (phoneNumber: '+971505550142', amountInFils: 12000, date: _now()),
      (phoneNumber: '+971525550117', amountInFils: 5000, date: _now()),
    ]);
  }

  final DateTime Function() _now;
  final Duration _delay;
  final bool _isOffline;
  final bool _isVerified;

  int _balanceInFils = 85000;
  final List<_Transaction> _transactions = [];
  final Set<String> _completedKeys = {};
  final List<Map<String, Object>> _beneficiaries = [
    {
      'id': '1',
      'nickname': 'Mum',
      'phoneNumber': '+971505550142',
      'isActive': true,
    },
    {
      'id': '2',
      'nickname': 'Office line',
      'phoneNumber': '+971525550117',
      'isActive': true,
    },
  ];

  Future<Response> handle(Request request) async {
    await Future<void>.delayed(_delay);
    if (_isOffline) throw const SocketException('Offline');
    return switch ((request.method, request.url.pathSegments)) {
      ('GET', ['account']) => _getAccount(),
      ('GET', ['beneficiaries']) => _getBeneficiaries(),
      ('POST', ['beneficiaries']) => _addBeneficiary(request),
      ('PATCH', ['beneficiaries', final id]) => _setActive(id, request),
      ('POST', ['top-ups']) => _topUp(request),
      _ => _reply(404, {'message': 'Not found.'}),
    };
  }

  Response _getAccount() =>
      _reply(200, {'balanceInFils': _balanceInFils, 'isVerified': _isVerified});

  Response _getBeneficiaries() =>
      _reply(200, [for (final item in _beneficiaries) _withUsage(item)]);

  Response _addBeneficiary(Request request) {
    final body = _bodyOf(request);
    final nickname = (body['nickname'] as String).trim();
    final phoneNumber = body['phoneNumber'] as String;

    if (nickname.isEmpty || nickname.length > 20) {
      return _reject('The nickname must be 1 to 20 characters.');
    }
    if (_beneficiaries.any((item) => item['phoneNumber'] == phoneNumber)) {
      return _reject('This number is already saved.');
    }
    if (_hasMaxActive) return _rejectMaxActive();

    final beneficiary = <String, Object>{
      'id': '${_beneficiaries.length + 1}',
      'nickname': nickname,
      'phoneNumber': phoneNumber,
      'isActive': true,
    };
    _beneficiaries.add(beneficiary);
    return _reply(201, _withUsage(beneficiary));
  }

  Response _setActive(String id, Request request) {
    final isActive = _bodyOf(request)['isActive'] as bool;
    final beneficiary = _beneficiaries.firstWhere((item) => item['id'] == id);

    if (isActive && _hasMaxActive) return _rejectMaxActive();

    beneficiary['isActive'] = isActive;
    return _reply(200, _withUsage(beneficiary));
  }

  Response _topUp(Request request) {
    final key = request.headers['Idempotency-Key'] ?? '';

    // This top-up was already done, so don't charge again.
    if (_completedKeys.contains(key)) return _reply(200, {});

    final body = _bodyOf(request);
    final amount = body['amountInFils'] as int;
    final beneficiary = _beneficiaries.firstWhere(
      (item) => item['id'] == body['beneficiaryId'],
    );
    final phoneNumber = beneficiary['phoneNumber'] as String;
    final limit = _isVerified
        ? TopUpLimits.verifiedPerBeneficiaryInFils
        : TopUpLimits.unverifiedPerBeneficiaryInFils;

    if (beneficiary['isActive'] == false) {
      return _reject('This beneficiary is not active.');
    }
    if (_usedThisMonth() + amount > TopUpLimits.totalPerMonthInFils) {
      return _reject('This is over your monthly total.');
    }
    if (_usedThisMonth(phoneNumber) + amount > limit) {
      return _reject('This is over the monthly limit for this beneficiary.');
    }
    if (amount + TopUpLimits.feeInFils > _balanceInFils) {
      return _reject('Your balance doesn’t cover this amount and the fee.');
    }

    _balanceInFils -= amount + TopUpLimits.feeInFils;
    _transactions.add((
      phoneNumber: phoneNumber,
      amountInFils: amount,
      date: _now(),
    ));
    _completedKeys.add(key);
    return _reply(201, {});
  }

  bool get _hasMaxActive =>
      _beneficiaries.where((item) => item['isActive'] == true).length >= 5;

  /// Adds up this month's top-ups, for one number or for all of them.
  int _usedThisMonth([String? phoneNumber]) {
    final today = _uaeTime(_now());
    var total = 0;
    for (final transaction in _transactions) {
      final date = _uaeTime(transaction.date);
      final isThisMonth = date.year == today.year && date.month == today.month;
      final isMatch =
          phoneNumber == null || transaction.phoneNumber == phoneNumber;
      if (isThisMonth && isMatch) total += transaction.amountInFils;
    }
    return total;
  }

  // The UAE is UTC+4 all year, so the month starts at UAE midnight.
  DateTime _uaeTime(DateTime date) =>
      date.toUtc().add(const Duration(hours: 4));

  Map<String, Object> _withUsage(Map<String, Object> beneficiary) => {
    ...beneficiary,
    'usedThisMonthInFils': _usedThisMonth(beneficiary['phoneNumber'] as String),
  };

  Map<String, dynamic> _bodyOf(Request request) =>
      jsonDecode(request.body) as Map<String, dynamic>;

  Response _rejectMaxActive() =>
      _reject('You can have at most 5 active beneficiaries.');

  Response _reject(String message) => _reply(422, {'message': message});

  Response _reply(int statusCode, Object body) => Response(
    jsonEncode(body),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}
