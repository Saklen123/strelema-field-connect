
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_task/core/database/app_database.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase appDatabase;
  late Directory testDirectory;

  setUpAll(() {
    sqfliteFfiInit();

    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp(
      'strelema_test_',
    );

    await sqflite.databaseFactory.setDatabasesPath(
      testDirectory.path,
    );

    appDatabase = AppDatabase(
      databaseName: 'test_grievances.db',
    );
  });

  tearDown(() async {
    await appDatabase.close();

    if (await testDirectory.exists()) {
      await testDirectory.delete(recursive: true);
    }
  });

  test('Grievances table is created successfully', () async {
    final db = await appDatabase.database;

    final tables = await db.rawQuery(
      '''
      SELECT name FROM sqlite_master
      WHERE type = 'table' AND name = ?
      ''',
      [AppDatabase.grievancesTable],
    );

    expect(tables, isNotEmpty);
  });

  test(
    'Grievance remains pending after reopening database',
    () async {
      final db = await appDatabase.database;

      await db.insert(
        AppDatabase.grievancesTable,
        {
          'id': 'test-grievance-001',
          'client_id': 1,
          'client_name': 'Test Client',
          'ward_id': 1,
          'ward_name': 'Test Ward',
          'category_id': 1,
          'category_name': 'Road Issue',
          'citizen_name': 'Test Citizen',
          'mobile_number': '0000000000',
          'sentiment': 'negative',
          'notes': 'Road requires maintenance',
          'photo_path': null,
          'sync_status': 'pending',
          'created_at': DateTime.now().toIso8601String(),
          'synced_at': null,
          'sync_attempts': 0,
          'last_sync_error': null,
        },
      );

      await appDatabase.close();

      final reopenedDatabase = await appDatabase.database;

      final grievances = await reopenedDatabase.query(
        AppDatabase.grievancesTable,
        where: 'id = ?',
        whereArgs: ['test-grievance-001'],
      );

      expect(grievances.length, 1);
      expect(grievances.first['sync_status'], 'pending');
      expect(grievances.first['citizen_name'], 'Test Citizen');
    },
  );
}