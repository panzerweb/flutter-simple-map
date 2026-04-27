import 'dart:convert';
import 'dart:io';

import 'package:map_sample/entities/business_entity.dart';
import 'package:path_provider/path_provider.dart';

class StorageService {
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/businesses.json');
  }

  Future<List<BusinessEntity>> loadBusinesses() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) return [];

      String contents = await file.readAsString();
      List<dynamic> jsonList = jsonDecode(contents);
      return jsonList.map((j) => BusinessEntity.fromJson(j)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveBusiness(BusinessEntity business) async {
    final businesses = await loadBusinesses();
    businesses.add(business);

    final file = await _localFile;
    String jsonString = jsonEncode(businesses.map((b) => b.toJson()).toList());
    await file.writeAsString(jsonString);
  }
}
