import 'package:sqflite/sqflite.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/mock_json_service.dart';

import '../models/category_model.dart';
import '../models/grievance_model.dart';

abstract class GrievanceLocalDataSource {
  Future<List<CategoryModel>> getCategories();

  Future<void> saveGrievance(GrievanceModel grievance);

  Future<List<GrievanceModel>> getGrievances();

  Future<List<GrievanceModel>> getPendingGrievances();

  Future<GrievanceModel?> getGrievanceById(String id);

  Future<int> getPendingCount();

  Future<int> getSyncedCount();

  Future<void> markAsSynced(String id);

  Future<void> markSyncFailed(String id, String error);
}

class GrievanceLocalDataSourceImpl implements GrievanceLocalDataSource {
  final AppDatabase appDatabase;
  final MockJsonService jsonService;

  GrievanceLocalDataSourceImpl({
    required this.appDatabase,
    required this.jsonService,
  });

  static const String _table = 'grievances';

  // ==========================================
  // GET ISSUE CATEGORIES
  // ==========================================

  @override
  Future<List<CategoryModel>> getCategories() async {
    final data = await jsonService.loadList(AppConstants.categoriesAsset);

    return data.map((item) => CategoryModel.fromJson(item)).toList();
  }

  // ==========================================
  // SAVE GRIEVANCE OFFLINE
  // ==========================================

  @override
  Future<void> saveGrievance(GrievanceModel grievance) async {
    final db = await appDatabase.database;

    await db.insert(
      _table,
      grievance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // ==========================================
  // GET ALL GRIEVANCES
  // ==========================================

  @override
  Future<List<GrievanceModel>> getGrievances() async {
    final db = await appDatabase.database;

    final records = await db.query(_table, orderBy: 'created_at DESC');

    return records.map((item) => GrievanceModel.fromMap(item)).toList();
  }

  // ==========================================
  // GET PENDING GRIEVANCES
  // ==========================================

  @override
  Future<List<GrievanceModel>> getPendingGrievances() async {
    final db = await appDatabase.database;

    final records = await db.query(
      _table,
      where: 'sync_status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );

    return records.map((item) => GrievanceModel.fromMap(item)).toList();
  }

  // ==========================================
  // GET GRIEVANCE BY ID
  // ==========================================

  @override
  Future<GrievanceModel?> getGrievanceById(String id) async {
    final db = await appDatabase.database;

    final records = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (records.isEmpty) {
      return null;
    }

    return GrievanceModel.fromMap(records.first);
  }

  // ==========================================
  // GET PENDING COUNT
  // ==========================================

  @override
  Future<int> getPendingCount() async {
    final db = await appDatabase.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM $_table '
      'WHERE sync_status = ?',
      ['pending'],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ==========================================
  // GET SYNCED COUNT
  // ==========================================

  @override
  Future<int> getSyncedCount() async {
    final db = await appDatabase.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM $_table '
      'WHERE sync_status = ?',
      ['synced'],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ==========================================
  // MARK GRIEVANCE AS SYNCED
  // ==========================================

  @override
  Future<void> markAsSynced(String id) async {
    final db = await appDatabase.database;

    await db.rawUpdate(
      '''
      UPDATE $_table
      SET sync_status = ?,
          synced_at = ?,
          sync_attempts = sync_attempts + 1,
          last_sync_error = NULL
      WHERE id = ? AND sync_status = ?
      ''',
      ['synced', DateTime.now().toUtc().toIso8601String(), id, 'pending'],
    );
  }

  // ==========================================
  // MARK SYNC FAILURE
  // ==========================================

  @override
  Future<void> markSyncFailed(String id, String error) async {
    final db = await appDatabase.database;

    await db.rawUpdate(
      '''
      UPDATE $_table
      SET sync_attempts = sync_attempts + 1,
          last_sync_error = ?
      WHERE id = ? AND sync_status = ?
      ''',
      [error, id, 'pending'],
    );
  }
}
