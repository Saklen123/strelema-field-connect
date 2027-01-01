import '../../../../core/errors/app_exception.dart';

import '../../../grievance/domain/entities/grievance_entity.dart';
import '../../../grievance/domain/repositories/grievance_repository.dart';

import '../repositories/sync_repository.dart';

class SyncGrievanceUseCase {
  final SyncRepository syncRepository;
  final GrievanceRepository grievanceRepository;

  SyncGrievanceUseCase(this.syncRepository, this.grievanceRepository);

  Future<void> call(GrievanceEntity grievance) async {
    // Never upload an already synced grievance.
    final existing = await grievanceRepository.getGrievanceById(grievance.id);

    if (existing == null) {
      throw const SyncException('Grievance record not found.');
    }

    if (existing.isSynced) return;

    try {
      // Simulated API request.
      await syncRepository.uploadGrievance(existing);
    } catch (error) {
      final message = error is AppException
          ? error.message
          : 'Synchronization failed.';

      await grievanceRepository.markSyncFailed(existing.id, message);

      rethrow;
    }

    // Only mark synced after receiving a valid response.
    await grievanceRepository.markAsSynced(existing.id);
  }
}
