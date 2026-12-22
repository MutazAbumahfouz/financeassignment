import 'package:financeassignment/core/network/api_client.dart';
import 'package:financeassignment/features/top_up/domain/repositories/top_up_repository.dart';

class TopUpRepositoryImpl implements TopUpRepository {
  const TopUpRepositoryImpl({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<void> topUp({
    required String beneficiaryId,
    required int amountInFils,
    required String idempotencyKey,
  }) async {
    await _apiClient.post(
      'top-ups',
      headers: {'Idempotency-Key': idempotencyKey},
      body: {'beneficiaryId': beneficiaryId, 'amountInFils': amountInFils},
    );
  }
}
