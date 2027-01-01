import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../errors/app_exception.dart';

class PhotoStorageService {
  final Uuid uuid;

  PhotoStorageService({required this.uuid});

  Future<Directory> _getPhotoDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();

    final directory = Directory(p.join(appDirectory.path, 'grievance_photos'));

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  Future<String> savePhoto(String sourcePath) async {
    try {
      final sourceFile = File(sourcePath);

      if (!await sourceFile.exists()) {
        throw const LocalDataException('Selected photo does not exist.');
      }

      final directory = await _getPhotoDirectory();

      final extension = p.extension(sourcePath);

      final fileName = '${uuid.v4()}$extension';

      final destinationPath = p.join(directory.path, fileName);

      await sourceFile.copy(destinationPath);

      return fileName;
    } on AppException {
      rethrow;
    } catch (_) {
      throw const LocalDataException('Unable to save photo locally.');
    }
  }

  Future<String> resolvePhotoPath(String fileName) async {
    if (fileName.isEmpty ||
        fileName == '.' ||
        fileName == '..' ||
        p.basename(fileName) != fileName) {
      throw const LocalDataException('Invalid photo filename.');
    }

    final directory = await _getPhotoDirectory();

    return p.join(directory.path, fileName);
  }

  Future<bool> photoExists(String fileName) async {
    final path = await resolvePhotoPath(fileName);

    return File(path).exists();
  }

  Future<void> deletePhoto(String fileName) async {
    final path = await resolvePhotoPath(fileName);

    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
