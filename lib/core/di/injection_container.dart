import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_task/features/sync/domain/repositories/sync_repository_impl.dart';
import 'package:get_it/get_it.dart';
import 'package:uuid/uuid.dart';

// CORE
import '../database/app_database.dart';
import '../network/dio_client.dart';
import '../network/mock_api_interceptor.dart';
import '../services/mock_json_service.dart';
import '../services/photo_storage_service.dart';

// DASHBOARD
import '../../features/dashboard/data/datasources/dashboard_local_datasource.dart';
import '../../features/dashboard/data/repositories/dashboard_repository.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/usecases/dashboard_usecases.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';

// GRIEVANCE
import '../../features/grievance/data/datasources/grievance_local_datasource.dart';
import '../../features/grievance/data/repositories/grievance_repository_impl.dart';
import '../../features/grievance/domain/repositories/grievance_repository.dart';
import '../../features/grievance/domain/usecases/grievance_usecases.dart';
import '../../features/grievance/presentation/bloc/grievance_bloc.dart';

// CONNECTIVITY
import '../../features/connectivity/bloc/connectivity_bloc.dart';

// SYNC

import '../../features/sync/domain/repositories/sync_repository.dart';
import '../../features/sync/domain/usecases/sync_grievance_usecase.dart';
import '../../features/sync/presentation/bloc/sync_bloc.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // EXTERNAL DEPENDENCIES

  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  sl.registerLazySingleton<Uuid>(() => const Uuid());

  // CORE SERVICES

  sl.registerLazySingleton<AppDatabase>(
    () => AppDatabase(),
    dispose: (database) => database.close(),
  );

  sl.registerLazySingleton<MockJsonService>(() => MockJsonService());

  sl.registerLazySingleton<PhotoStorageService>(
    () => PhotoStorageService(uuid: sl<Uuid>()),
  );

  // MOCK API

  sl.registerLazySingleton<MockApiInterceptor>(
    () => MockApiInterceptor(
      appDatabase: sl<AppDatabase>(),
      connectivity: sl<Connectivity>(),
    ),
  );

  sl.registerLazySingleton<Dio>(
    () => DioClient.create(mockApiInterceptor: sl<MockApiInterceptor>()),
    dispose: (dio) => dio.close(force: true),
  );

  // DASHBOARD DATA SOURCE

  sl.registerLazySingleton<DashboardLocalDataSource>(
    () => DashboardLocalDataSourceImpl(jsonService: sl<MockJsonService>()),
  );

  // DASHBOARD REPOSITORY

  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      localDataSource: sl<DashboardLocalDataSource>(),
    ),
  );

  // DASHBOARD USE CASES

  sl.registerLazySingleton<GetClientsUseCase>(
    () => GetClientsUseCase(sl<DashboardRepository>()),
  );

  sl.registerLazySingleton<GetDashboardUseCase>(
    () => GetDashboardUseCase(sl<DashboardRepository>()),
  );

  sl.registerLazySingleton<GetWardsUseCase>(
    () => GetWardsUseCase(sl<DashboardRepository>()),
  );

  // DASHBOARD BLOC

  sl.registerFactory<DashboardBloc>(
    () => DashboardBloc(
      getClientsUseCase: sl<GetClientsUseCase>(),
      getDashboardUseCase: sl<GetDashboardUseCase>(),
      getWardsUseCase: sl<GetWardsUseCase>(),
    ),
  );

  // GRIEVANCE DATA SOURCE

  sl.registerLazySingleton<GrievanceLocalDataSource>(
    () => GrievanceLocalDataSourceImpl(
      appDatabase: sl<AppDatabase>(),
      jsonService: sl<MockJsonService>(),
    ),
  );

  // GRIEVANCE REPOSITORY

  sl.registerLazySingleton<GrievanceRepository>(
    () => GrievanceRepositoryImpl(
      localDataSource: sl<GrievanceLocalDataSource>(),
    ),
  );

  // GRIEVANCE USE CASES

  sl.registerLazySingleton<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(sl<GrievanceRepository>()),
  );

  sl.registerLazySingleton<SaveGrievanceUseCase>(
    () => SaveGrievanceUseCase(
      sl<GrievanceRepository>(),
      sl<DashboardRepository>(),
    ),
  );

  sl.registerLazySingleton<GetGrievancesUseCase>(
    () => GetGrievancesUseCase(sl<GrievanceRepository>()),
  );

  sl.registerLazySingleton<GetPendingGrievancesUseCase>(
    () => GetPendingGrievancesUseCase(sl<GrievanceRepository>()),
  );

  sl.registerLazySingleton<GetSyncCountsUseCase>(
    () => GetSyncCountsUseCase(sl<GrievanceRepository>()),
  );

  // GRIEVANCE BLOC

  sl.registerFactory<GrievanceBloc>(
    () => GrievanceBloc(
      getClientsUseCase: sl<GetClientsUseCase>(),
      getWardsUseCase: sl<GetWardsUseCase>(),
      getCategoriesUseCase: sl<GetCategoriesUseCase>(),
      saveGrievanceUseCase: sl<SaveGrievanceUseCase>(),
      photoStorageService: sl<PhotoStorageService>(),
      uuid: sl<Uuid>(),
    ),
  );

  // CONNECTIVITY BLOC

  sl.registerFactory<ConnectivityBloc>(
    () => ConnectivityBloc(connectivity: sl<Connectivity>()),
  );

  // SYNC REPOSITORY

  sl.registerLazySingleton<SyncRepository>(
    () => SyncRepositoryImpl(
      dio: sl<Dio>(),
      photoStorageService: sl<PhotoStorageService>(),
    ),
  );

  // SYNC USE CASE

  sl.registerLazySingleton<SyncGrievanceUseCase>(
    () => SyncGrievanceUseCase(sl<SyncRepository>(), sl<GrievanceRepository>()),
  );

  // SYNC BLOC

  sl.registerFactory<SyncBloc>(
    () => SyncBloc(
      getGrievancesUseCase: sl<GetGrievancesUseCase>(),
      getPendingGrievancesUseCase: sl<GetPendingGrievancesUseCase>(),
      syncGrievanceUseCase: sl<SyncGrievanceUseCase>(),
    ),
  );
}
