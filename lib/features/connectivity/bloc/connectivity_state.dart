import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';

enum NetworkStatus { initial, checking, online, offline, failure }

class ConnectivityState extends Equatable {
  final NetworkStatus status;
  final List<ConnectivityResult> connections;
  final String errorMessage;

  const ConnectivityState({
    this.status = NetworkStatus.initial,
    this.connections = const [],
    this.errorMessage = '',
  });

  bool get isOnline => status == NetworkStatus.online;

  bool get isOffline => status == NetworkStatus.offline;

  bool get isChecking =>
      status == NetworkStatus.initial || status == NetworkStatus.checking;

  bool get isWifi => connections.contains(ConnectivityResult.wifi);

  bool get isMobile => connections.contains(ConnectivityResult.mobile);

  bool get isEthernet => connections.contains(ConnectivityResult.ethernet);

  bool get isVpn => connections.contains(ConnectivityResult.vpn);

  String get connectionName {
    if (isChecking) {
      return 'Checking connection...';
    }

    if (status == NetworkStatus.failure) {
      return 'Connection status unavailable';
    }

    if (isOffline) {
      return 'No network connection';
    }

    if (isWifi) {
      return 'Wi-Fi connected';
    }

    if (isMobile) {
      return 'Mobile data connected';
    }

    if (isEthernet) {
      return 'Ethernet connected';
    }

    if (isVpn) {
      return 'VPN connected';
    }

    return 'Network connected';
  }

  ConnectivityState copyWith({
    NetworkStatus? status,
    List<ConnectivityResult>? connections,
    String? errorMessage,
  }) {
    return ConnectivityState(
      status: status ?? this.status,
      connections: connections ?? this.connections,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, connections, errorMessage];
}
