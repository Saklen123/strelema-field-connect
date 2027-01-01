import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/mock_json_service.dart';

import '../models/client_model.dart';
import '../models/dashboard_model.dart';
import '../models/ward_model.dart';

abstract class DashboardLocalDataSource {
  Future<List<ClientModel>> getClients();

  Future<DashboardModel> getDashboard(int clientId);

  Future<List<WardModel>> getWards(int clientId);
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  final MockJsonService jsonService;

  DashboardLocalDataSourceImpl({required this.jsonService});

  @override
  Future<List<ClientModel>> getClients() async {
    final data = await jsonService.loadList(AppConstants.clientsAsset);

    return data.map(ClientModel.fromJson).toList();
  }

  @override
  Future<DashboardModel> getDashboard(int clientId) async {
    final data = await jsonService.loadList(AppConstants.dashboardAsset);

    for (final item in data) {
      if (item['client_id'] == clientId) {
        return DashboardModel.fromJson(item);
      }
    }

    throw const LocalDataException('Dashboard data not found for this client.');
  }

  @override
  Future<List<WardModel>> getWards(int clientId) async {
    final data = await jsonService.loadList(AppConstants.wardsAsset);

    return data
        .where((item) => item['client_id'] == clientId)
        .map(WardModel.fromJson)
        .toList();
  }
}
