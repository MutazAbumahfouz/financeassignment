import 'package:financeassignment/core/network/api_client.dart';
import 'package:financeassignment/core/network/cached_api.dart';
import 'package:financeassignment/core/utils/fetched.dart';
import 'package:financeassignment/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:financeassignment/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:financeassignment/features/beneficiaries/domain/repositories/beneficiaries_repository.dart';

class BeneficiariesRepositoryImpl implements BeneficiariesRepository {
  const BeneficiariesRepositoryImpl({
    required this._apiClient,
    required this._cachedApi,
  });

  final ApiClient _apiClient;
  final CachedApi _cachedApi;

  @override
  Future<Fetched<List<Beneficiary>>> getBeneficiaries() async {
    final result = await _cachedApi.get('beneficiaries');
    return (
      data: [
        for (final item in result.data as List<dynamic>)
          BeneficiaryModel.fromJson(item as Map<String, dynamic>),
      ],
      isFromCache: result.isFromCache,
    );
  }

  @override
  Future<Beneficiary> addBeneficiary({
    required String nickname,
    required String phoneNumber,
  }) async {
    final json = await _apiClient.post(
      'beneficiaries',
      body: {'nickname': nickname, 'phoneNumber': phoneNumber},
    );
    return BeneficiaryModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<Beneficiary> setBeneficiaryActive({
    required String id,
    required bool isActive,
  }) async {
    final json = await _apiClient.patch(
      'beneficiaries/$id',
      body: {'isActive': isActive},
    );
    return BeneficiaryModel.fromJson(json as Map<String, dynamic>);
  }
}
