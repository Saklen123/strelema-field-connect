import 'package:equatable/equatable.dart';

import '../../../grievance/domain/entities/grievance_entity.dart';

import 'sync_event.dart';

enum SyncStatus { initial, loading, ready, syncing, failure }

class SyncState extends Equatable {
  final SyncStatus status;
  final List<GrievanceEntity> records;
  final SyncFilter filter;

  final int totalToSync;
  final int processed;
  final int successful;
  final int failed;
  final int runId;

  final String message;
  final String errorMessage;

  const SyncState({
    this.status = SyncStatus.initial,
    this.records = const [],
    this.filter = SyncFilter.all,
    this.totalToSync = 0,
    this.processed = 0,
    this.successful = 0,
    this.failed = 0,
    this.runId = 0,
    this.message = '',
    this.errorMessage = '',
  });

  bool get isSyncing => status == SyncStatus.syncing;

  int get totalCount => records.length;

  int get pendingCount => records.where((item) => !item.isSynced).length;

  int get syncedCount => records.where((item) => item.isSynced).length;

  double get progress => totalToSync == 0 ? 0 : processed / totalToSync;

  List<GrievanceEntity> get filteredRecords {
    switch (filter) {
      case SyncFilter.all:
        return records;

      case SyncFilter.pending:
        return records.where((item) => !item.isSynced).toList();

      case SyncFilter.synced:
        return records.where((item) => item.isSynced).toList();
    }
  }

  SyncState copyWith({
    SyncStatus? status,
    List<GrievanceEntity>? records,
    SyncFilter? filter,
    int? totalToSync,
    int? processed,
    int? successful,
    int? failed,
    int? runId,
    String? message,
    String? errorMessage,
  }) {
    return SyncState(
      status: status ?? this.status,
      records: records ?? this.records,
      filter: filter ?? this.filter,
      totalToSync: totalToSync ?? this.totalToSync,
      processed: processed ?? this.processed,
      successful: successful ?? this.successful,
      failed: failed ?? this.failed,
      runId: runId ?? this.runId,
      message: message ?? this.message,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    records,
    filter,
    totalToSync,
    processed,
    successful,
    failed,
    runId,
    message,
    errorMessage,
  ];
}
