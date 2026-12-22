import 'package:bloc_test/bloc_test.dart';
import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/features/account/domain/entities/user.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:financeassignment/features/top_up/domain/repositories/top_up_repository.dart';
import 'package:financeassignment/features/top_up/domain/usecases/check_top_up.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_event.dart';
import 'package:financeassignment/features/top_up/presentation/bloc/top_up_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Remembers every key it receives and fails with [error] when it is set.
class FakeTopUpRepository implements TopUpRepository {
  final List<String> keys = [];
  AppException? error;

  @override
  Future<void> topUp({
    required String beneficiaryId,
    required int amountInFils,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    final error = this.error;
    if (error != null) throw error;
  }
}

void main() {
  late FakeTopUpRepository repository;

  setUp(() => repository = FakeTopUpRepository());

  TopUpBloc createBloc({int balanceInFils = 85000}) => TopUpBloc(
    repository: repository,
    user: User(balanceInFils: balanceInFils, isVerified: false),
    beneficiary: const Beneficiary(
      id: '1',
      nickname: 'Mum',
      phoneNumber: '+971505550142',
      isActive: true,
      toppedUpAmountByFils: 0,
    ),
    totalUsedInFils: 0,
  );

  blocTest<TopUpBloc, TopUpState>(
    'goes from submitting to success',
    build: createBloc,
    act: (bloc) => bloc
      ..add(const TopUpAmountSelected(5000))
      ..add(const TopUpSubmitted()),
    expect: () => const [
      TopUpState(amountInFils: 5000),
      TopUpState(amountInFils: 5000, status: TopUpStatus.submitting),
      TopUpState(amountInFils: 5000, status: TopUpStatus.success),
    ],
  );

  blocTest<TopUpBloc, TopUpState>(
    'sends nothing when the rules reject the amount',
    build: () => createBloc(balanceInFils: 5000),
    act: (bloc) => bloc
      ..add(const TopUpAmountSelected(5000))
      ..add(const TopUpSubmitted()),
    expect: () => const [
      TopUpState(
        amountInFils: 5000,
        rejection: TopUpRejection.insufficientBalance,
      ),
    ],
    verify: (_) => expect(repository.keys, isEmpty),
  );

  blocTest<TopUpBloc, TopUpState>(
    'sends one request when confirm is tapped twice',
    build: createBloc,
    act: (bloc) => bloc
      ..add(const TopUpAmountSelected(5000))
      ..add(const TopUpSubmitted())
      ..add(const TopUpSubmitted()),
    verify: (_) => expect(repository.keys, hasLength(1)),
  );

  blocTest<TopUpBloc, TopUpState>(
    'sends the same key again after a lost reply',
    setUp: () => repository.error = const NoResponseException(),
    build: createBloc,
    act: (bloc) async {
      bloc
        ..add(const TopUpAmountSelected(5000))
        ..add(const TopUpSubmitted());
      await bloc.stream.firstWhere(
        (state) => state.status == TopUpStatus.failure,
      );
      repository.error = null;
      bloc.add(const TopUpSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.status, TopUpStatus.success);
      expect(repository.keys, hasLength(2));
      expect(repository.keys.first, repository.keys.last);
    },
  );

  blocTest<TopUpBloc, TopUpState>(
    'uses a new key when the amount changes',
    setUp: () => repository.error = const ServerException(),
    build: createBloc,
    act: (bloc) async {
      bloc
        ..add(const TopUpAmountSelected(5000))
        ..add(const TopUpSubmitted());
      await bloc.stream.firstWhere(
        (state) => state.status == TopUpStatus.failure,
      );
      bloc
        ..add(const TopUpAmountSelected(1000))
        ..add(const TopUpSubmitted());
    },
    verify: (_) {
      expect(repository.keys, hasLength(2));
      expect(repository.keys.first, isNot(repository.keys.last));
    },
  );
}
