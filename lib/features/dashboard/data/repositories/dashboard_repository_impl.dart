import '../../../../core/errors/app_exception.dart';

import '../../domain/entities/client_entity.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/entities/ward_entity.dart';

import '../datasources/dashboard_local_datasource.dart';
import 'dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardLocalDataSource localDataSource;

  DashboardRepositoryImpl({required this.localDataSource});

  @override
  Future<List<ClientEntity>> getClients() async {
    try {
      return await localDataSource.getClients();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const LocalDataException('Unable to load clients.');
    }
  }

  @override
  Future<DashboardEntity> getDashboard(int clientId) async {
    try {
      return await localDataSource.getDashboard(clientId);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const LocalDataException('Unable to load dashboard statistics.');
    }
  }

  @override
  Future<List<WardEntity>> getWards(int clientId) async {
    try {
      return await localDataSource.getWards(clientId);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const LocalDataException('Unable to load ward information.');
    }
  }
}
