import 'package:financeassignment/core/utils/fetched.dart';
import 'package:financeassignment/features/account/domain/entities/user.dart';

abstract interface class AccountRepository {
  Future<Fetched<User>> getUser();
}
