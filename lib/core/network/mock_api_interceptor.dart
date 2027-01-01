import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../database/app_database.dart';

class MockApiInterceptor extends Interceptor {
  final AppDatabase appDatabase;
  final Connectivity connectivity;

  final bool failFirstAttempt;

  final Set<String> _failedOnce = {};

  MockApiInterceptor({
    required this.appDatabase,
    required this.connectivity,
    this.failFirstAttempt = const bool.fromEnvironment(
      'MOCK_FAIL_FIRST_ATTEMPT',
      defaultValue: false,
    ),
  });

  static const String _receiptsTable = 'mock_sync_receipts';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      // Only support our mock synchronization endpoint.
      if (options.method.toUpperCase() != 'POST' ||
          options.uri.path != ApiConstants.syncGrievance) {
        _reject(options, handler, 404, 'Mock endpoint not found.');
        return;
      }

      final data = options.data;

      if (data is! FormData) {
        _reject(options, handler, 400, 'Invalid grievance payload.');
        return;
      }

      final fields = Map<String, String>.fromEntries(data.fields);

      final grievanceId = fields['grievance_id'];

      final idempotencyKey = options.headers['idempotency-key'];

      if (grievanceId == null ||
          grievanceId.trim().isEmpty ||
          grievanceId != idempotencyKey) {
        _reject(options, handler, 400, 'Invalid grievance ID.');
        return;
      }

      if (!await _hasNetwork()) {
        _rejectOffline(options, handler);
        return;
      }

      // Simulate API response time.
      await Future<void>.delayed(AppConstants.mockResponseDelay);

      // Check again in case connectivity was lost.
      if (!await _hasNetwork()) {
        _rejectOffline(options, handler);
        return;
      }

      final db = await appDatabase.database;

      final duplicate = await db.transaction<bool>((txn) async {
        // Separate table for simulated server receipts.
        await txn.execute('''
            CREATE TABLE IF NOT EXISTS $_receiptsTable (
              grievance_id TEXT PRIMARY KEY NOT NULL,
              received_at TEXT NOT NULL,
              photo_bytes INTEGER NOT NULL DEFAULT 0
            )
          ''');

        final existing = await txn.query(
          _receiptsTable,
          where: 'grievance_id = ?',
          whereArgs: [grievanceId],
          limit: 1,
        );

        // Already processed: acknowledge without
        // inserting another record.
        if (existing.isNotEmpty) {
          return true;
        }

        // Optional deterministic failure for testing.
        if (failFirstAttempt && _failedOnce.add(grievanceId)) {
          throw const _SimulatedFailure();
        }

        final photoBytes = data.files.fold<int>(
          0,
          (total, entry) => total + entry.value.length,
        );

        await txn.insert(_receiptsTable, {
          'grievance_id': grievanceId,
          'received_at': DateTime.now().toUtc().toIso8601String(),
          'photo_bytes': photoBytes,
        });

        return false;
      });

      handler.resolve(
        Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: duplicate ? 200 : 201,
          data: {
            'success': true,
            'message': duplicate
                ? 'Grievance already synchronized.'
                : 'Mock synchronization successful.',
            'data': {
              'grievance_id': grievanceId,
              'sync_status': 'synced',
              'duplicate': duplicate,
            },
          },
        ),
      );
    } on _SimulatedFailure {
      _reject(options, handler, 503, 'Simulated server error. Please retry.');
    } catch (_) {
      _reject(options, handler, 500, 'Mock synchronization failed.');
    }
  }

  Future<bool> _hasNetwork() async {
    final results = await connectivity.checkConnectivity();

    return results.any((result) => result != ConnectivityResult.none);
  }

  void _rejectOffline(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'No network connection.',
      ),
    );
  }

  void _reject(
    RequestOptions options,
    RequestInterceptorHandler handler,
    int statusCode,
    String message,
  ) {
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        message: message,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: statusCode,
          data: {'success': false, 'message': message},
        ),
      ),
    );
  }
}

class _SimulatedFailure implements Exception {
  const _SimulatedFailure();
}
