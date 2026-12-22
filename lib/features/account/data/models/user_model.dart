import 'package:financeassignment/features/account/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({required super.isVerified, required super.balanceInFils});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      isVerified: json['isVerified'] as bool,
      balanceInFils: json['balanceInFils'] as int,
    );
  }
}
