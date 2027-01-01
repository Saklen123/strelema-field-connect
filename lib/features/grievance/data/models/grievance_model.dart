import '../../domain/entities/grievance_entity.dart';

class GrievanceModel extends GrievanceEntity {
  const GrievanceModel({
    required super.id,
    required super.clientId,
    required super.clientName,
    required super.wardId,
    required super.wardName,
    required super.categoryId,
    required super.categoryName,
    required super.citizenName,
    required super.mobileNumber,
    required super.sentiment,
    required super.notes,
    required super.createdAt,
    super.photoPath,
    super.syncStatus,
    super.syncedAt,
    super.syncAttempts,
    super.lastSyncError,
  });

  factory GrievanceModel.fromMap(Map<String, dynamic> map) {
    return GrievanceModel(
      id: map['id'] as String,
      clientId: map['client_id'] as int,
      clientName: map['client_name'] as String,
      wardId: map['ward_id'] as int,
      wardName: map['ward_name'] as String,
      categoryId: map['category_id'] as int,
      categoryName: map['category_name'] as String,
      citizenName: map['citizen_name'] as String,
      mobileNumber: map['mobile_number'] as String,
      sentiment: CitizenSentiment.values.byName(map['sentiment'] as String),
      notes: map['notes'] as String,
      photoPath: map['photo_path'] as String?,
      syncStatus: GrievanceSyncStatus.values.byName(
        map['sync_status'] as String,
      ),
      createdAt: DateTime.parse(map['created_at'] as String),
      syncedAt: map['synced_at'] == null
          ? null
          : DateTime.parse(map['synced_at'] as String),
      syncAttempts: map['sync_attempts'] as int,
      lastSyncError: map['last_sync_error'] as String?,
    );
  }

  factory GrievanceModel.fromEntity(GrievanceEntity entity) {
    return GrievanceModel(
      id: entity.id,
      clientId: entity.clientId,
      clientName: entity.clientName,
      wardId: entity.wardId,
      wardName: entity.wardName,
      categoryId: entity.categoryId,
      categoryName: entity.categoryName,
      citizenName: entity.citizenName,
      mobileNumber: entity.mobileNumber,
      sentiment: entity.sentiment,
      notes: entity.notes,
      photoPath: entity.photoPath,
      syncStatus: entity.syncStatus,
      createdAt: entity.createdAt,
      syncedAt: entity.syncedAt,
      syncAttempts: entity.syncAttempts,
      lastSyncError: entity.lastSyncError,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'client_name': clientName,
      'ward_id': wardId,
      'ward_name': wardName,
      'category_id': categoryId,
      'category_name': categoryName,
      'citizen_name': citizenName,
      'mobile_number': mobileNumber,
      'sentiment': sentiment.name,
      'notes': notes,
      'photo_path': photoPath,
      'sync_status': syncStatus.name,
      'created_at': createdAt.toUtc().toIso8601String(),
      'synced_at': syncedAt?.toUtc().toIso8601String(),
      'sync_attempts': syncAttempts,
      'last_sync_error': lastSyncError,
    };
  }

  Map<String, dynamic> toSyncJson() {
    return {
      'grievance_id': id,
      'client_id': clientId,
      'ward_id': wardId,
      'category_id': categoryId,
      'citizen_name': citizenName,
      'mobile_number': mobileNumber,
      'sentiment': sentiment.name,
      'notes': notes,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }
}
