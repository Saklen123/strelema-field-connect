import '../entities/category_entity.dart';
import '../entities/grievance_entity.dart';

abstract class GrievanceRepository {
  Future<List<CategoryEntity>> getCategories();

  Future<void> saveGrievance(GrievanceEntity grievance);

  Future<List<GrievanceEntity>> getGrievances();

  Future<List<GrievanceEntity>> getPendingGrievances();

  Future<GrievanceEntity?> getGrievanceById(String id);

  Future<int> getPendingCount();

  Future<int> getSyncedCount();

  Future<void> markAsSynced(String id);

  Future<void> markSyncFailed(String id, String error);
}
