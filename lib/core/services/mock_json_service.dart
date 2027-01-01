import 'dart:convert';

import 'package:flutter/services.dart';

import '../errors/app_exception.dart';

class MockJsonService {
  final AssetBundle _bundle;

  MockJsonService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  Future<List<Map<String, dynamic>>> loadList(String assetPath) async {
    try {
      final jsonString = await _bundle.loadString(assetPath);

      final decoded = jsonDecode(jsonString);

      if (decoded is! List) {
        throw const LocalDataException('Invalid JSON data format.');
      }

      return decoded.map<Map<String, dynamic>>((item) {
        if (item is! Map<String, dynamic>) {
          throw const LocalDataException('Invalid JSON record.');
        }

        return item;
      }).toList();
    } on LocalDataException {
      rethrow;
    } catch (_) {
      throw LocalDataException('Unable to load local data: $assetPath');
    }
  }
}
