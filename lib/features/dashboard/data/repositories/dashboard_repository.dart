import 'package:flutter_task/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:flutter_task/features/dashboard/domain/entities/ward_entity.dart';

import '../../domain/entities/client_entity.dart';

abstract class DashboardRepository {
  Future<List<ClientEntity>> getClients();

  Future<DashboardEntity> getDashboard(int clientId);

  Future<List<WardEntity>> getWards(int clientId);
}
