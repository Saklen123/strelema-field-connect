import 'package:equatable/equatable.dart';

import '../../domain/entities/client_entity.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/entities/ward_entity.dart';
import 'dashboard_event.dart';

enum DashboardStatus { initial, loading, success, empty, failure }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final List<ClientEntity> clients;
  final ClientEntity? selectedClient;
  final DashboardEntity? dashboard;
  final List<WardEntity> wards;
  final String searchQuery;
  final WardFilter filter;
  final String errorMessage;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.clients = const [],
    this.selectedClient,
    this.dashboard,
    this.wards = const [],
    this.searchQuery = '',
    this.filter = WardFilter.all,
    this.errorMessage = '',
  });

  List<WardEntity> get filteredWards {
    final query = searchQuery.trim().toLowerCase();

    return wards
        .where((ward) {
          final matchesSearch =
              ward.name.toLowerCase().contains(query) ||
              ward.area.toLowerCase().contains(query);

          bool matchesFilter = true;

          switch (filter) {
            case WardFilter.all:
              break;

            case WardFilter.highPending:
              matchesFilter = ward.pending >= 20;
              break;

            case WardFilter.lowOutreach:
              matchesFilter = ward.outreach < 75;
              break;
          }

          return matchesSearch && matchesFilter;
        })
        .toList(growable: false);
  }

  DashboardState copyWith({
    DashboardStatus? status,
    List<ClientEntity>? clients,
    ClientEntity? selectedClient,
    DashboardEntity? dashboard,
    List<WardEntity>? wards,
    String? searchQuery,
    WardFilter? filter,
    String? errorMessage,
  }) {
    return DashboardState(
      status: status ?? this.status,
      clients: clients ?? this.clients,
      selectedClient: selectedClient ?? this.selectedClient,
      dashboard: dashboard ?? this.dashboard,
      wards: wards ?? this.wards,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    clients,
    selectedClient,
    dashboard,
    wards,
    searchQuery,
    filter,
    errorMessage,
  ];
}
