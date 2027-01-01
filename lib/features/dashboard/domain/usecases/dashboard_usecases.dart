import 'package:flutter_task/features/dashboard/data/repositories/dashboard_repository.dart';

import '../entities/client_entity.dart';
import '../entities/dashboard_entity.dart';
import '../entities/ward_entity.dart';

class GetClientsUseCase {
  final DashboardRepository repository;

  GetClientsUseCase(this.repository);

  Future<List<ClientEntity>> call() {
    return repository.getClients();
  }
}

class GetDashboardUseCase {
  final DashboardRepository repository;

  GetDashboardUseCase(this.repository);

  Future<DashboardEntity> call(int clientId) {
    return repository.getDashboard(clientId);
  }
}

class GetWardsUseCase {
  final DashboardRepository repository;

  GetWardsUseCase(this.repository);

  Future<List<WardEntity>> call(int clientId) {
    return repository.getWards(clientId);
  }
}
