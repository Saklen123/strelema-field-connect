import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/photo_storage_service.dart';

import '../../../dashboard/domain/entities/client_entity.dart';
import '../../../dashboard/domain/usecases/dashboard_usecases.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/grievance_entity.dart';
import '../../domain/usecases/grievance_usecases.dart';

import 'grievance_event.dart';
import 'grievance_state.dart';

class GrievanceBloc extends Bloc<GrievanceEvent, GrievanceState> {
  final GetClientsUseCase getClientsUseCase;
  final GetWardsUseCase getWardsUseCase;
  final GetCategoriesUseCase getCategoriesUseCase;
  final SaveGrievanceUseCase saveGrievanceUseCase;
  final PhotoStorageService photoStorageService;
  final Uuid uuid;

  GrievanceBloc({
    required this.getClientsUseCase,
    required this.getWardsUseCase,
    required this.getCategoriesUseCase,
    required this.saveGrievanceUseCase,
    required this.photoStorageService,
    required this.uuid,
  }) : super(const GrievanceState()) {
    on<GrievanceEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(
    GrievanceEvent event,
    Emitter<GrievanceState> emit,
  ) async {
    if (event is GrievanceStarted) {
      await _onStarted(emit);
    } else if (event is GrievanceReset) {
      if (!state.isSubmitting) {
        emit(
          GrievanceState(
            status: GrievanceStatus.ready,
            clients: state.clients,
            categories: state.categories,
          ),
        );
      }
    } else if (state.status != GrievanceStatus.ready) {
      return;
    } else if (event is GrievanceClientChanged) {
      await _onClientChanged(event, emit);
    } else if (event is GrievanceWardChanged) {
      _onWardChanged(event, emit);
    } else if (event is GrievanceCategoryChanged) {
      _onCategoryChanged(event, emit);
    } else if (event is GrievanceSentimentChanged) {
      emit(state.copyWith(sentiment: event.sentiment, errorMessage: ''));
    } else if (event is GrievancePhotoSelected) {
      emit(state.copyWith(photoPath: event.path, errorMessage: ''));
    } else if (event is GrievancePhotoRemoved) {
      emit(state.copyWith(clearPhoto: true, errorMessage: ''));
    } else if (event is GrievanceSubmitted) {
      await _onSubmitted(event, emit);
    }
  }

  Future<void> _onStarted(Emitter<GrievanceState> emit) async {
    emit(const GrievanceState(status: GrievanceStatus.loading));

    try {
      final results = await Future.wait<Object>([
        getClientsUseCase(),
        getCategoriesUseCase(),
      ]);

      final clients = results[0] as List<ClientEntity>;
      final categories = results[1] as List<CategoryEntity>;

      if (clients.isEmpty || categories.isEmpty) {
        throw const LocalDataException(
          'Client or category information is unavailable.',
        );
      }

      emit(
        GrievanceState(
          status: GrievanceStatus.ready,
          clients: List.unmodifiable(clients),
          categories: List.unmodifiable(categories),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GrievanceStatus.failure,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onClientChanged(
    GrievanceClientChanged event,
    Emitter<GrievanceState> emit,
  ) async {
    ClientEntity? client;

    for (final item in state.clients) {
      if (item.id == event.clientId) {
        client = item;
        break;
      }
    }

    if (client == null) return;

    emit(
      state.copyWith(
        status: GrievanceStatus.loadingWards,
        selectedClient: client,
        clearWard: true,
        wards: const [],
        errorMessage: '',
      ),
    );

    try {
      final wards = await getWardsUseCase(client.id);

      emit(
        state.copyWith(
          status: GrievanceStatus.ready,
          wards: List.unmodifiable(wards),
          errorMessage: wards.isEmpty
              ? 'No wards available for this client.'
              : '',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: GrievanceStatus.ready,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  void _onWardChanged(
    GrievanceWardChanged event,
    Emitter<GrievanceState> emit,
  ) {
    for (final ward in state.wards) {
      if (ward.id == event.wardId) {
        emit(state.copyWith(selectedWard: ward, errorMessage: ''));

        return;
      }
    }
  }

  void _onCategoryChanged(
    GrievanceCategoryChanged event,
    Emitter<GrievanceState> emit,
  ) {
    for (final category in state.categories) {
      if (category.id == event.categoryId) {
        emit(state.copyWith(selectedCategory: category, errorMessage: ''));

        return;
      }
    }
  }

  Future<void> _onSubmitted(
    GrievanceSubmitted event,
    Emitter<GrievanceState> emit,
  ) async {
    if (!state.canSubmit) {
      emit(
        state.copyWith(errorMessage: 'Please complete all required fields.'),
      );

      return;
    }

    final citizenName = event.citizenName.trim();
    final mobileNumber = event.mobileNumber.trim();

    if (citizenName.isEmpty) {
      emit(state.copyWith(errorMessage: 'Citizen name is required.'));

      return;
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(mobileNumber)) {
      emit(
        state.copyWith(errorMessage: 'Enter a valid 10-digit mobile number.'),
      );

      return;
    }

    emit(state.copyWith(status: GrievanceStatus.submitting, errorMessage: ''));

    String? savedPhoto;

    try {
      final grievanceId = uuid.v4();

      // Copy the temporary image into permanent storage.
      if (state.photoPath != null) {
        savedPhoto = await photoStorageService.savePhoto(state.photoPath!);
      }

      final grievance = GrievanceEntity(
        id: grievanceId,
        clientId: state.selectedClient!.id,
        clientName: state.selectedClient!.name,
        wardId: state.selectedWard!.id,
        wardName: state.selectedWard!.name,
        categoryId: state.selectedCategory!.id,
        categoryName: state.selectedCategory!.name,
        citizenName: citizenName,
        mobileNumber: mobileNumber,
        sentiment: state.sentiment,
        notes: event.notes.trim(),
        photoPath: savedPhoto,
        createdAt: DateTime.now().toUtc(),
        syncStatus: GrievanceSyncStatus.pending,
      );

      // Save to SQLite without calling any API.
      await saveGrievanceUseCase(grievance);

      emit(
        state.copyWith(
          status: GrievanceStatus.success,
          submittedId: grievanceId,
          errorMessage: '',
        ),
      );
    } catch (error) {
      // Remove an orphaned photo if database saving fails.
      if (savedPhoto != null) {
        try {
          await photoStorageService.deletePhoto(savedPhoto);
        } catch (_) {
          // Preserve the original submission error.
        }
      }

      emit(
        state.copyWith(
          status: GrievanceStatus.ready,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  String _errorMessage(Object error) {
    return error is AppException
        ? error.message
        : 'Something went wrong. Please try again.';
  }
}
