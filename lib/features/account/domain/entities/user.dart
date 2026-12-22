import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({required this.isVerified, required this.balanceInFils});
  final bool isVerified;
  final int balanceInFils;

  @override
  List<Object?> get props => [isVerified, balanceInFils];
}
