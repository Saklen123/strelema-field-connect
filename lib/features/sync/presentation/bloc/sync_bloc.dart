import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';

import '../../../grievance/domain/usecases/grievance_usecases.dart';

import '../../domain/usecases/sync_grievance_usecase.dart';

import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final GetGrievancesUseCase getGrievancesUseCase;

  final GetPendingGrievancesUseCase getPendingGrievancesUseCase;

  final SyncGrievanceUseCase syncGrievanceUseCase;

  SyncBloc({
    required this.getGrievancesUseCase,
    required this.getPendingGrievancesUseCase,
    required this.syncGrievanceUseCase,
  }) : super(const SyncState()) {
    on<SyncEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(SyncEvent event, Emitter<SyncState> emit) async {
    if (event is SyncQueueRequested) {
      await _loadQueue(emit);
    } else if (event is SyncRequested) {
      await _syncGrievances(event, emit);
    } else if (event is SyncFilterChanged) {
      emit(state.copyWith(filter: event.filter));
    }
  }

  // Load all SQLite grievance records.
  Future<void> _loadQueue(Emitter<SyncState> emit) async {
    emit(
      state.copyWith(status: SyncStatus.loading, message: '', errorMessage: ''),
    );

    try {
      final records = await getGrievancesUseCase();

      emit(
        state.copyWith(
          status: SyncStatus.ready,
          records: List.unmodifiable(records),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: SyncStatus.failure,
          errorMessage: _getError(error),
        ),
      );
    }
  }

  // Synchronize all pending records or one selected record.
  Future<void> _syncGrievances(
    SyncRequested event,
    Emitter<SyncState> emit,
  ) async {
    if (state.status != SyncStatus.ready || event.runId != state.runId) {
      return;
    }

    emit(
      state.copyWith(
        status: SyncStatus.syncing,
        totalToSync: 0,
        processed: 0,
        successful: 0,
        failed: 0,
        runId: state.runId + 1,
        message: '',
        errorMessage: '',
      ),
    );

    try {
      final pending = await getPendingGrievancesUseCase();

      final records = event.grievanceId == null
          ? pending
          : pending.where((item) => item.id == event.grievanceId).toList();

      emit(state.copyWith(totalToSync: records.length));

      int successful = 0;
      int failed = 0;
      int processed = 0;

      for (final grievance in records) {
        try {
          await syncGrievanceUseCase(grievance);

          successful++;
        } catch (_) {
          failed++;
        }

        processed++;

        emit(
          state.copyWith(
            processed: processed,
            successful: successful,
            failed: failed,
          ),
        );
      }

      // Reload SQLite after synchronization.
      final updatedRecords = await getGrievancesUseCase();

      final String message;

      if (records.isEmpty) {
        message = 'No pending grievances to synchronize.';
      } else if (failed == 0) {
        message = '$successful grievance(s) synchronized successfully.';
      } else {
        message =
            '$successful synchronized, $failed pending. '
            'You can retry failed records.';
      }

      emit(
        state.copyWith(
          status: SyncStatus.ready,
          records: List.unmodifiable(updatedRecords),
          successful: successful,
          failed: failed,
          message: message,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: SyncStatus.failure,
          errorMessage: _getError(error),
        ),
      );
    }
  }

  String _getError(Object error) {
    return error is AppException
        ? error.message
        : 'Unable to complete synchronization.';
  }
}
