import 'package:equatable/equatable.dart';

enum SyncFilter { all, pending, synced }

abstract class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

class SyncQueueRequested extends SyncEvent {
  const SyncQueueRequested();
}

class SyncRequested extends SyncEvent {
  final String? grievanceId;
  final int runId;

  const SyncRequested({this.grievanceId, required this.runId});

  @override
  List<Object?> get props => [grievanceId, runId];
}

class SyncFilterChanged extends SyncEvent {
  final SyncFilter filter;

  const SyncFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}
