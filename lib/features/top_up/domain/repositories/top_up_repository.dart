abstract interface class TopUpRepository {
  Future<void> topUp({
    required String beneficiaryId,
    required int amountInFils,
    required String idempotencyKey,
  });
}
