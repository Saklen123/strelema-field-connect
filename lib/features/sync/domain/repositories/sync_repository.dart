import '../../../grievance/domain/entities/grievance_entity.dart';

abstract class SyncRepository {
  Future<void> uploadGrievance(GrievanceEntity grievance);
}
