import '../../../../core/errors/app_exception.dart';

import '../../../dashboard/data/repositories/dashboard_repository.dart';

import '../entities/category_entity.dart';
import '../entities/grievance_entity.dart';
import '../repositories/grievance_repository.dart';

// ==========================================
// GET ISSUE CATEGORIES
// ==========================================

class GetCategoriesUseCase {
  final GrievanceRepository repository;

  GetCategoriesUseCase(this.repository);

  Future<List<CategoryEntity>> call() {
    return repository.getCategories();
  }
}

// ==========================================
// SAVE GRIEVANCE
// ==========================================

class SaveGrievanceUseCase {
  final GrievanceRepository repository;
  final DashboardRepository dashboardRepository;

  SaveGrievanceUseCase(this.repository, this.dashboardRepository);

  Future<void> call(GrievanceEntity grievance) async {
    // Validate unique ID.

    if (grievance.id.trim().isEmpty) {
      throw const ValidationException('Grievance ID is required.');
    }

    // Validate citizen name.

    if (grievance.citizenName.trim().isEmpty) {
      throw const ValidationException('Citizen name is required.');
    }

    // Validate mobile number.

    if (!RegExp(r'^[0-9]{10}$').hasMatch(grievance.mobileNumber)) {
      throw const ValidationException('Enter a valid 10-digit mobile number.');
    }

    // Validate client.

    final clients = await dashboardRepository.getClients();

    final validClient = clients.any(
      (client) =>
          client.id == grievance.clientId &&
          client.name == grievance.clientName,
    );

    if (!validClient) {
      throw const ValidationException('Invalid client selected.');
    }

    // Validate ward belongs to selected client.

    final wards = await dashboardRepository.getWards(grievance.clientId);

    final validWard = wards.any(
      (ward) =>
          ward.id == grievance.wardId &&
          ward.clientId == grievance.clientId &&
          ward.name == grievance.wardName,
    );

    if (!validWard) {
      throw const ValidationException('Invalid ward for the selected client.');
    }

    // Validate category.

    final categories = await repository.getCategories();

    final validCategory = categories.any(
      (category) =>
          category.id == grievance.categoryId &&
          category.name == grievance.categoryName,
    );

    if (!validCategory) {
      throw const ValidationException('Invalid issue category selected.');
    }

    // Validate initial synchronization status.

    if (grievance.syncStatus != GrievanceSyncStatus.pending ||
        grievance.syncedAt != null ||
        grievance.syncAttempts != 0) {
      throw const ValidationException(
        'Invalid initial synchronization status.',
      );
    }

    // Save locally in SQLite.

    await repository.saveGrievance(grievance);
  }
}

// ==========================================
// GET ALL GRIEVANCES
// ==========================================

class GetGrievancesUseCase {
  final GrievanceRepository repository;

  GetGrievancesUseCase(this.repository);

  Future<List<GrievanceEntity>> call() {
    return repository.getGrievances();
  }
}

// ==========================================
// GET PENDING GRIEVANCES
// ==========================================

class GetPendingGrievancesUseCase {
  final GrievanceRepository repository;

  GetPendingGrievancesUseCase(this.repository);

  Future<List<GrievanceEntity>> call() {
    return repository.getPendingGrievances();
  }
}

// ==========================================
// GET SYNC COUNTS
// ==========================================

class GetSyncCountsUseCase {
  final GrievanceRepository repository;

  GetSyncCountsUseCase(this.repository);

  Future<({int pending, int synced})> call() async {
    final records = await repository.getGrievances();

    final pending = records
        .where((item) => item.syncStatus == GrievanceSyncStatus.pending)
        .length;

    final synced = records
        .where((item) => item.syncStatus == GrievanceSyncStatus.synced)
        .length;

    return (pending: pending, synced: synced);
  }
}
