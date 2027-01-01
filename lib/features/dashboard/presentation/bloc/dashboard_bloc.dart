import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';

import '../../domain/entities/client_entity.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/entities/ward_entity.dart';
import '../../domain/usecases/dashboard_usecases.dart';

import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetClientsUseCase getClientsUseCase;
  final GetDashboardUseCase getDashboardUseCase;
  final GetWardsUseCase getWardsUseCase;

  DashboardBloc({
    required this.getClientsUseCase,
    required this.getDashboardUseCase,
    required this.getWardsUseCase,
  }) : super(const DashboardState()) {
    on<DashboardEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(
    DashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (event is DashboardStarted) {
      await _onStarted(emit);
    } else if (event is DashboardClientChanged) {
      await _onClientChanged(event, emit);
    } else if (event is DashboardRefreshed) {
      await _onRefreshed(emit);
    } else if (event is DashboardSearchChanged) {
      emit(state.copyWith(searchQuery: event.query));
    } else if (event is DashboardFilterChanged) {
      emit(state.copyWith(filter: event.filter));
    }
  }

  Future<void> _onStarted(Emitter<DashboardState> emit) async {
    emit(state.copyWith(status: DashboardStatus.loading, errorMessage: ''));

    try {
      final clients = await getClientsUseCase();

      if (clients.isEmpty) {
        emit(const DashboardState(status: DashboardStatus.empty));
        return;
      }

      final selectedClient = clients.first;

      await _loadClient(selectedClient, clients, emit);
    } catch (error) {
      _emitFailure(error, emit);
    }
  }

  Future<void> _onClientChanged(
    DashboardClientChanged event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.selectedClient?.id == event.clientId &&
        state.status == DashboardStatus.success) {
      return;
    }

    ClientEntity? selectedClient;

    for (final client in state.clients) {
      if (client.id == event.clientId) {
        selectedClient = client;
        break;
      }
    }

    if (selectedClient == null) {
      _emitFailure(const LocalDataException('Client not found.'), emit);
      return;
    }

    try {
      await _loadClient(selectedClient, state.clients, emit);
    } catch (error) {
      _emitFailure(error, emit);
    }
  }

  Future<void> _onRefreshed(Emitter<DashboardState> emit) async {
    final selectedClient = state.selectedClient;

    if (selectedClient == null) {
      await _onStarted(emit);
      return;
    }

    try {
      await _loadClient(
        selectedClient,
        state.clients,
        emit,
        preserveFilters: true,
      );
    } catch (error) {
      _emitFailure(error, emit);
    }
  }

  Future<void> _loadClient(
    ClientEntity client,
    List<ClientEntity> clients,
    Emitter<DashboardState> emit, {
    bool preserveFilters = false,
  }) async {
    final searchQuery = preserveFilters ? state.searchQuery : '';

    final filter = preserveFilters ? state.filter : WardFilter.all;

    emit(
      DashboardState(
        status: DashboardStatus.loading,
        clients: List.unmodifiable(clients),
        selectedClient: client,
        searchQuery: searchQuery,
        filter: filter,
      ),
    );

    final results = await Future.wait<Object>([
      getDashboardUseCase(client.id),
      getWardsUseCase(client.id),
    ]);

    final dashboard = results[0] as DashboardEntity;

    final wards = results[1] as List<WardEntity>;

    emit(
      DashboardState(
        status: DashboardStatus.success,
        clients: List.unmodifiable(clients),
        selectedClient: client,
        dashboard: dashboard,
        wards: List.unmodifiable(wards),
        searchQuery: searchQuery,
        filter: filter,
      ),
    );
  }

  void _emitFailure(Object error, Emitter<DashboardState> emit) {
    emit(
      state.copyWith(
        status: DashboardStatus.failure,
        errorMessage: error is AppException
            ? error.message
            : 'Unable to load dashboard data.',
      ),
    );
  }
}
