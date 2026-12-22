import 'package:financeassignment/core/network/cached_api.dart';
import 'package:financeassignment/core/utils/fetched.dart';
import 'package:financeassignment/features/account/data/models/user_model.dart';
import 'package:financeassignment/features/account/domain/entities/user.dart';
import 'package:financeassignment/features/account/domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl({required this._cachedApi});

  final CachedApi _cachedApi;

  @override
  Future<Fetched<User>> getUser() async {
    final result = await _cachedApi.get('account');
    return (
      data: UserModel.fromJson(result.data as Map<String, dynamic>),
      isFromCache: result.isFromCache,
    );
  }
}
