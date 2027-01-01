import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'connectivity_event.dart';
import 'connectivity_state.dart';

class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  final Connectivity connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _isClosing = false;
  int _networkRevision = 0;

  ConnectivityBloc({required this.connectivity})
    : super(const ConnectivityState()) {
    on<ConnectivityEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(
    ConnectivityEvent event,
    Emitter<ConnectivityState> emit,
  ) async {
    if (event is ConnectivityStarted) {
      await _onStarted(emit);
    } else if (event is ConnectivityChanged) {
      _updateConnectivity(event.results, emit);
    } else if (event is ConnectivityCheckRequested) {
      await _checkConnectivity(emit);
    } else if (event is ConnectivityMonitoringFailed) {
      emit(
        const ConnectivityState(
          status: NetworkStatus.failure,
          errorMessage: 'Unable to monitor network connectivity.',
        ),
      );
    }
  }

  // ==========================================
  // START CONNECTIVITY MONITORING
  // ==========================================

  Future<void> _onStarted(Emitter<ConnectivityState> emit) async {
    if (_isClosing) return;

    try {
      // Prevent duplicate stream subscriptions.
      await _connectivitySubscription?.cancel();

      if (_isClosing) return;

      _connectivitySubscription = connectivity.onConnectivityChanged.listen(
        (results) {
          _networkRevision++;

          if (!_isClosing && !isClosed) {
            add(ConnectivityChanged(results));
          }
        },
        onError: (Object error) {
          _networkRevision++;

          if (!_isClosing && !isClosed) {
            add(const ConnectivityMonitoringFailed());
          }
        },
      );

      await _checkConnectivity(emit);
    } catch (_) {
      if (_isClosing) return;

      emit(
        const ConnectivityState(
          status: NetworkStatus.failure,
          errorMessage: 'Unable to start connectivity monitoring.',
        ),
      );
    }
  }

  // ==========================================
  // CHECK CURRENT NETWORK
  // ==========================================

  Future<void> _checkConnectivity(Emitter<ConnectivityState> emit) async {
    if (_isClosing) return;

    emit(state.copyWith(status: NetworkStatus.checking, errorMessage: ''));

    final revision = _networkRevision;

    try {
      final results = await connectivity.checkConnectivity();

      if (_isClosing || emit.isDone) return;

      // Ignore an outdated check if the stream has
      // already reported a newer network change.
      if (revision != _networkRevision) return;

      _updateConnectivity(results, emit);
    } catch (_) {
      if (_isClosing || emit.isDone) return;

      if (revision != _networkRevision) return;

      emit(
        const ConnectivityState(
          status: NetworkStatus.failure,
          errorMessage: 'Unable to check network connectivity.',
        ),
      );
    }
  }

  // ==========================================
  // UPDATE NETWORK STATE
  // ==========================================

  void _updateConnectivity(
    List<ConnectivityResult> results,
    Emitter<ConnectivityState> emit,
  ) {
    final activeConnections =
        results
            .where((result) => result != ConnectivityResult.none)
            .toSet()
            .toList()
          ..sort((a, b) => a.index.compareTo(b.index));

    final hasConnection = activeConnections.isNotEmpty;

    emit(
      ConnectivityState(
        status: hasConnection ? NetworkStatus.online : NetworkStatus.offline,
        connections: List.unmodifiable(activeConnections),
      ),
    );
  }

  // ==========================================
  // DISPOSE STREAM SUBSCRIPTION
  // ==========================================

  @override
  Future<void> close() async {
    _isClosing = true;

    try {
      await _connectivitySubscription?.cancel();
      _connectivitySubscription = null;
    } finally {
      await super.close();
    }
  }
}
