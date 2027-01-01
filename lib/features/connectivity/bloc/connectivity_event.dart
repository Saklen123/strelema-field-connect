import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';

abstract class ConnectivityEvent extends Equatable {
  const ConnectivityEvent();

  @override
  List<Object?> get props => [];
}

// Start monitoring connectivity.
class ConnectivityStarted extends ConnectivityEvent {
  const ConnectivityStarted();
}

// Automatically triggered when network changes.
class ConnectivityChanged extends ConnectivityEvent {
  final List<ConnectivityResult> results;

  const ConnectivityChanged(this.results);

  @override
  List<Object?> get props => [results];
}

// Manually check connectivity.
class ConnectivityCheckRequested extends ConnectivityEvent {
  const ConnectivityCheckRequested();
}

// Handle connectivity monitoring errors.
class ConnectivityMonitoringFailed extends ConnectivityEvent {
  const ConnectivityMonitoringFailed();
}
