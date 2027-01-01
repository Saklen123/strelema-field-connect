import 'package:equatable/equatable.dart';

enum CitizenSentiment { positive, neutral, negative }

enum GrievanceSyncStatus { pending, synced }

class GrievanceEntity extends Equatable {
  final String id;
  final int clientId;
  final String clientName;
  final int wardId;
  final String wardName;
  final int categoryId;
  final String categoryName;
  final String citizenName;
  final String mobileNumber;
  final CitizenSentiment sentiment;
  final String notes;
  final String? photoPath;
  final GrievanceSyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime? syncedAt;
  final int syncAttempts;
  final String? lastSyncError;

  const GrievanceEntity({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.wardId,
    required this.wardName,
    required this.categoryId,
    required this.categoryName,
    required this.citizenName,
    required this.mobileNumber,
    required this.sentiment,
    required this.notes,
    required this.createdAt,
    this.photoPath,
    this.syncStatus = GrievanceSyncStatus.pending,
    this.syncedAt,
    this.syncAttempts = 0,
    this.lastSyncError,
  });

  bool get isSynced => syncStatus == GrievanceSyncStatus.synced;

  @override
  List<Object?> get props => [
    id,
    clientId,
    clientName,
    wardId,
    wardName,
    categoryId,
    categoryName,
    citizenName,
    mobileNumber,
    sentiment,
    notes,
    photoPath,
    syncStatus,
    createdAt,
    syncedAt,
    syncAttempts,
    lastSyncError,
  ];
}
