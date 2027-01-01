import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/photo_storage_service.dart';

import '../../../grievance/data/models/grievance_model.dart';
import '../../../grievance/domain/entities/grievance_entity.dart';

import '../../domain/repositories/sync_repository.dart';

class SyncRepositoryImpl implements SyncRepository {
  final Dio dio;
  final PhotoStorageService photoStorageService;

  SyncRepositoryImpl({required this.dio, required this.photoStorageService});

  @override
  Future<void> uploadGrievance(GrievanceEntity grievance) async {
    try {
      final model = GrievanceModel.fromEntity(grievance);

      final payload = model.toSyncJson();

      // Attach the permanent local photo if present.
      if (grievance.photoPath != null) {
        final path = await photoStorageService.resolvePhotoPath(
          grievance.photoPath!,
        );

        if (!await File(path).exists()) {
          throw const SyncException('Attached photo could not be found.');
        }

        payload['photo'] = await MultipartFile.fromFile(
          path,
          filename: grievance.photoPath!,
        );
      }

      final formData = FormData.fromMap(payload);

      final response = await dio.post(
        ApiConstants.syncGrievance,
        data: formData,
        options: Options(headers: {'idempotency-key': grievance.id}),
      );

      final data = response.data;

      if (data is! Map || data['success'] != true) {
        throw const SyncException('Synchronization was not confirmed.');
      }

      final result = data['data'];

      if (result is! Map ||
          result['grievance_id'] != grievance.id ||
          result['sync_status'] != 'synced') {
        throw const SyncException('Invalid synchronization response.');
      }
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionError) {
        throw const SyncException('No network connection. Please retry.');
      }

      final responseData = error.response?.data;

      if (responseData is Map && responseData['message'] is String) {
        throw SyncException(responseData['message'] as String);
      }

      throw const SyncException('Synchronization failed. Please retry.');
    } on AppException {
      rethrow;
    } catch (_) {
      throw const SyncException('Unable to synchronize grievance.');
    }
  }
}
