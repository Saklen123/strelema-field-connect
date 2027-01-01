import '../../../../core/errors/app_exception.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/grievance_entity.dart';
import '../../domain/repositories/grievance_repository.dart';

import '../datasources/grievance_local_datasource.dart';
import '../models/grievance_model.dart';

class GrievanceRepositoryImpl implements GrievanceRepository {
  final GrievanceLocalDataSource localDataSource;

  GrievanceRepositoryImpl({required this.localDataSource});

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const DatabaseException(
        'Unable to complete local storage operation.',
      );
    }
  }

  // ==========================================
  // GET CATEGORIES
  // ==========================================

  @override
  Future<List<CategoryEntity>> getCategories() {
    return _execute(() => localDataSource.getCategories());
  }

  // ==========================================
  // SAVE GRIEVANCE
  // ==========================================

  @override
  Future<void> saveGrievance(GrievanceEntity grievance) {
    return _execute(() {
      final model = GrievanceModel.fromEntity(grievance);

      return localDataSource.saveGrievance(model);
    });
  }

  // ==========================================
  // GET ALL GRIEVANCES
  // ==========================================

  @override
  Future<List<GrievanceEntity>> getGrievances() {
    return _execute(() => localDataSource.getGrievances());
  }

  // ==========================================
  // GET PENDING GRIEVANCES
  // ==========================================

  @override
  Future<List<GrievanceEntity>> getPendingGrievances() {
    return _execute(() => localDataSource.getPendingGrievances());
  }

  // ==========================================
  // GET GRIEVANCE BY ID
  // ==========================================

  @override
  Future<GrievanceEntity?> getGrievanceById(String id) {
    return _execute(() => localDataSource.getGrievanceById(id));
  }

  // ==========================================
  // GET PENDING COUNT
  // ==========================================

  @override
  Future<int> getPendingCount() {
    return _execute(() => localDataSource.getPendingCount());
  }

  // ==========================================
  // GET SYNCED COUNT
  // ==========================================

  @override
  Future<int> getSyncedCount() {
    return _execute(() => localDataSource.getSyncedCount());
  }

  // ==========================================
  // MARK AS SYNCED
  // ==========================================

  @override
  Future<void> markAsSynced(String id) {
    return _execute(() => localDataSource.markAsSynced(id));
  }

  // ==========================================
  // MARK SYNC FAILURE
  // ==========================================

  @override
  Future<void> markSyncFailed(String id, String error) {
    return _execute(() => localDataSource.markSyncFailed(id, error));
  }
}
