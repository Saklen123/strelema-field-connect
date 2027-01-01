import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_task/core/errors/app_exception.dart';

import 'package:flutter_task/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:flutter_task/features/dashboard/domain/entities/client_entity.dart';
import 'package:flutter_task/features/dashboard/domain/entities/ward_entity.dart';

import 'package:flutter_task/features/grievance/domain/entities/category_entity.dart';
import 'package:flutter_task/features/grievance/domain/entities/grievance_entity.dart';
import 'package:flutter_task/features/grievance/domain/repositories/grievance_repository.dart';
import 'package:flutter_task/features/grievance/domain/usecases/grievance_usecases.dart';

class MockGrievanceRepository extends Mock implements GrievanceRepository {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockGrievanceRepository grievanceRepository;
  late MockDashboardRepository dashboardRepository;
  late SaveGrievanceUseCase saveUseCase;

  const client = ClientEntity(
    id: 1,
    name: 'Siddharth Shirole',
    constituency: 'Shivajinagar',
    district: 'Pune',
    state: 'Maharashtra',
  );

  const ward = WardEntity(
    id: 101,
    clientId: 1,
    name: 'Ward 01',
    area: 'Zone A',
    totalVoters: 24500,
    outreach: 78.5,
    resolved: 120,
    pending: 18,
  );

  const category = CategoryEntity(id: 2, name: 'Water Supply');

  GrievanceEntity createGrievance({
    String citizenName = 'Demo Citizen',
    String mobile = '0000000000',
    int wardId = 101,
    int categoryId = 2,
  }) {
    return GrievanceEntity(
      id: 'test-grievance-id',
      clientId: 1,
      clientName: client.name,
      wardId: wardId,
      wardName: ward.name,
      categoryId: categoryId,
      categoryName: category.name,
      citizenName: citizenName,
      mobileNumber: mobile,
      sentiment: CitizenSentiment.neutral,
      notes: 'Demo grievance',
      createdAt: DateTime.utc(2027, 1, 1),
    );
  }

  setUp(() {
    grievanceRepository = MockGrievanceRepository();
    dashboardRepository = MockDashboardRepository();

    saveUseCase = SaveGrievanceUseCase(
      grievanceRepository,
      dashboardRepository,
    );

    when(() => dashboardRepository.getClients())
        .thenAnswer((_) async => [client]);

    when(() => dashboardRepository.getWards(1)).thenAnswer((_) async => [ward]);

    when(() => grievanceRepository.getCategories())
        .thenAnswer((_) async => [category]);
  });

  test('Rejects empty citizen name', () async {
    final grievance = createGrievance(citizenName: '');

    await expectLater(
      saveUseCase(grievance),
      throwsA(isA<ValidationException>()),
    );

    verifyNever(() => grievanceRepository.saveGrievance(grievance));
  });

  test('Rejects invalid mobile number', () async {
    final grievance = createGrievance(mobile: '12345');

    await expectLater(
      saveUseCase(grievance),
      throwsA(isA<ValidationException>()),
    );

    verifyNever(() => grievanceRepository.saveGrievance(grievance));
  });

  test('Rejects ward belonging to another client', () async {
    final grievance = createGrievance(wardId: 201);

    await expectLater(
      saveUseCase(grievance),
      throwsA(isA<ValidationException>()),
    );

    verifyNever(() => grievanceRepository.saveGrievance(grievance));
  });

  test('Rejects invalid issue category', () async {
    final grievance = createGrievance(categoryId: 999);

    await expectLater(
      saveUseCase(grievance),
      throwsA(isA<ValidationException>()),
    );

    verifyNever(() => grievanceRepository.saveGrievance(grievance));
  });

  test('Saves valid grievance successfully', () async {
    final grievance = createGrievance();

    when(() => grievanceRepository.saveGrievance(grievance))
        .thenAnswer((_) async {});

    await saveUseCase(grievance);

    verify(() => grievanceRepository.saveGrievance(grievance)).called(1);
  });
}
