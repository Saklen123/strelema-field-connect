import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class DashboardStarted extends DashboardEvent {
  const DashboardStarted();
}

class DashboardClientChanged extends DashboardEvent {
  final int clientId;

  const DashboardClientChanged(this.clientId);

  @override
  List<Object?> get props => [clientId];
}

class DashboardRefreshed extends DashboardEvent {
  const DashboardRefreshed();
}

class DashboardSearchChanged extends DashboardEvent {
  final String query;

  const DashboardSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

enum WardFilter { all, highPending, lowOutreach }

class DashboardFilterChanged extends DashboardEvent {
  final WardFilter filter;

  const DashboardFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}
