import 'package:bloc_test/bloc_test.dart';
import 'package:financeassignment/core/errors/app_exception.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:financeassignment/features/beneficiaries/domain/repositories/beneficiaries_repository.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:financeassignment/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockBeneficiariesRepository extends Mock
    implements BeneficiariesRepository {}

Beneficiary mum({required bool isActive}) => Beneficiary(
  id: '1',
  nickname: 'Mum',
  phoneNumber: '+971505550142',
  isActive: isActive,
  toppedUpAmountByFils: 0,
);

void main() {
  late MockBeneficiariesRepository repository;

  setUp(() => repository = MockBeneficiariesRepository());

  BeneficiariesBloc createBloc() => BeneficiariesBloc(repository: repository);

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'loads the list and remembers that it came from the cache',
    setUp: () => when(
      () => repository.getBeneficiaries(),
    ).thenAnswer((_) async => (data: [mum(isActive: true)], isFromCache: true)),
    build: createBloc,
    act: (bloc) => bloc.add(const BeneficiariesLoadRequested()),
    expect: () => [
      const BeneficiariesLoading(),
      BeneficiariesLoaded(
        beneficiaries: [mum(isActive: true)],
        isFromCache: true,
      ),
    ],
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'shows a failure when loading fails',
    setUp: () => when(
      () => repository.getBeneficiaries(),
    ).thenThrow(const OfflineException()),
    build: createBloc,
    act: (bloc) => bloc.add(const BeneficiariesLoadRequested()),
    expect: () => [const BeneficiariesLoading(), isA<BeneficiariesFailure>()],
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'updates only the beneficiary that changed',
    setUp: () => when(
      () => repository.setBeneficiaryActive(id: '1', isActive: false),
    ).thenAnswer((_) async => mum(isActive: false)),
    build: createBloc,
    seed: () => BeneficiariesLoaded(beneficiaries: [mum(isActive: true)]),
    act: (bloc) =>
        bloc.add(const BeneficiaryActiveChanged(id: '1', isActive: false)),
    expect: () => [
      BeneficiariesLoaded(
        beneficiaries: [mum(isActive: true)],
        updatingId: '1',
      ),
      BeneficiariesLoaded(beneficiaries: [mum(isActive: false)]),
    ],
  );

  blocTest<BeneficiariesBloc, BeneficiariesState>(
    'keeps the list and shows the reason when the backend says no',
    setUp: () => when(
      () => repository.setBeneficiaryActive(id: '1', isActive: true),
    ).thenThrow(const RejectedException('At most 5.')),
    build: createBloc,
    seed: () => BeneficiariesLoaded(beneficiaries: [mum(isActive: false)]),
    act: (bloc) =>
        bloc.add(const BeneficiaryActiveChanged(id: '1', isActive: true)),
    skip: 1,
    expect: () => [
      BeneficiariesLoaded(
        beneficiaries: [mum(isActive: false)],
        errorMessage: 'At most 5.',
      ),
    ],
  );
}
