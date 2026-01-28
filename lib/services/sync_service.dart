import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart'; // For database connection if needed, though we operate on file
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/s3/s3_api.dart';
import 'package:drift_flutter/drift_flutter.dart';

class SyncService {
  static const String _dbName = 'learntube_db';
  static const String _prefsFileName = 'app_preferences.json';

  // --- File Location Helpers ---

  Future<File> getDatabaseFile() async {
    // drift_flutter default location
    final docDir = await getApplicationDocumentsDirectory();
    return File(p.join(docDir.path, '$_dbName.sqlite')); 
  }

  Future<File> getPrefsFile() async {
    final docDir = await getApplicationDocumentsDirectory();
    return File(p.join(docDir.path, _prefsFileName));
  }

  // --- Export Data ---

  Future<void> _exportPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final Map<String, dynamic> prefsMap = {};

    for (String key in keys) {
      // Skip S3 Config and Sync Password from sync to avoid circular overwrite or leaking
      if (key.startsWith('s3_') || key == 'sync_password') continue;

      final value = prefs.get(key);
      prefsMap[key] = value;
    }

    final file = await getPrefsFile();
    await file.writeAsString(jsonEncode(prefsMap));
  }

  Future<void> _importPreferences() async {
    final file = await getPrefsFile();
    if (!await file.exists()) return;

    final content = await file.readAsString();
    final Map<String, dynamic> prefsMap = jsonDecode(content);
    final prefs = await SharedPreferences.getInstance();

    for (var entry in prefsMap.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is List) {
        await prefs.setStringList(key, value.cast<String>());
      }
    }
  }

  // --- S3 Operations ---

  Future<void> uploadToS3(String bucket) async {
    // 1. Export Prefs to local file
    await _exportPreferences();

    // 2. Locate DB File
    final dbFile = await getDatabaseFile();
    if (!await dbFile.exists()) {
      // Try 'learntube_db' without extension if sqlite doesn't exist
      final docDir = await getApplicationDocumentsDirectory();
      final altFile = File(p.join(docDir.path, _dbName));
      if (await altFile.exists()) {
         // Copy to a temp sqlite file for upload consistency or just use it
      } else {
        throw Exception('Database file not found at ${dbFile.path}');
      }
    }

    // 3. Upload DB
    final dbBytes = await dbFile.readAsBytes();
    await S3Api.putObject(
      bucket: bucket,
      objectName: '$_dbName.sqlite',
      objectBytes: dbBytes,
    );

    // 4. Upload Prefs
    final prefsFile = await getPrefsFile();
    if (await prefsFile.exists()) {
      final prefsBytes = await prefsFile.readAsBytes();
      await S3Api.putObject(
        bucket: bucket,
        objectName: _prefsFileName,
        objectBytes: prefsBytes,
      );
    }
  }

  Future<void> pullFromS3(String bucket) async {
    // 1. Download DB
    try {
      final dbBytes = await S3Api.getObject(
        bucket: bucket,
        objectName: '$_dbName.sqlite',
      );
      final dbFile = await getDatabaseFile();
      await dbFile.writeAsBytes(dbBytes, flush: true);
    } catch (e) {
      print('DB Download failed: $e');
      rethrow;
    }

    // 2. Download Prefs
    try {
      final prefsBytes = await S3Api.getObject(
        bucket: bucket,
        objectName: _prefsFileName,
      );
      final prefsFile = await getPrefsFile();
      await prefsFile.writeAsBytes(prefsBytes, flush: true);
      
      // 3. Import Prefs
      await _importPreferences();
    } catch (e) {
       print('Prefs Download failed or not found: $e');
       // Non-critical if prefs don't exist
    }
  }
}
