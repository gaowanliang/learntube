import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../app_config.local.dart';

class RemoteVideo {
  final String id;
  final String title;
  final String cefrLevel;
  final String desc;
  final int duration;
  final String uploader;
  final String uploadDate;
  final Map<String, String> files;
  final String originalUrl;

  RemoteVideo({
    required this.id,
    required this.title,
    required this.cefrLevel,
    required this.desc,
    required this.duration,
    required this.uploader,
    required this.uploadDate,
    required this.files,
    required this.originalUrl,
  });

  factory RemoteVideo.fromJson(Map<String, dynamic> json) {
    int duration = 0;
    if (json['duration'] is int) {
      duration = json['duration'];
    } else if (json['duration'] is String) {
      duration = int.tryParse(json['duration']) ?? 0;
    }

    Map<String, String> filesMap = {};
    if (json['files'] is Map) {
      (json['files'] as Map).forEach((key, value) {
        if (value != null) {
          filesMap[key.toString()] = value.toString();
        }
      });
    }

    return RemoteVideo(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      cefrLevel: json['cefr_level']?.toString() ?? '',
      desc: json['desc']?.toString() ?? '',
      duration: duration,
      uploader: json['uploader']?.toString() ?? '',
      uploadDate: json['upload_date']?.toString() ?? '',
      files: filesMap,
      originalUrl: json['original_url']?.toString() ?? '',
    );
  }

  String? get videoUrl {
    final baseUrl = AppConfig.baseMediaUrl;
    final pathPrefix = '$cefrLevel/$id/';

    // 1. Search by extension (more robust)
    for (var entry in files.entries) {
      final val = entry.value.toLowerCase();
      if (val.contains('.mp4') ||
          val.contains('.webm') ||
          val.contains('.mkv') ||
          val.contains('.avi') ||
          val.contains('.mov') ||
          val.contains('.m4v')) {
        // print('Found video by extension: $baseUrl$pathPrefix${entry.value}}');
        return '$baseUrl$pathPrefix${entry.value}';
      }
    }

    // 2. Search by key
    if (files.containsKey('video')) {
      return '$baseUrl$pathPrefix${files['video']}';
    }
    if (files.containsKey('720p')) return '$baseUrl$pathPrefix${files['720p']}';
    if (files.containsKey('1080p')) {
      return '$baseUrl$pathPrefix${files['1080p']}';
    }

    return null;
  }

  String? get subtitleUrl {
    final baseUrl = AppConfig.baseMediaUrl;
    final pathPrefix = '$cefrLevel/$id/';

    // 1. Search by extension
    for (var entry in files.entries) {
      final val = entry.value.toLowerCase();
      if (val.contains('.srt') ||
          val.contains('.vtt') ||
          val.contains('.ass') ||
          val.contains('.lrc')) {
        // print('Found subtitle by extension: $baseUrl$pathPrefix${entry.value}');
        return '$baseUrl$pathPrefix${entry.value}';
      }
    }

    // 2. Search by key
    if (files.containsKey('subtitle')) {
      return '$baseUrl$pathPrefix${files['subtitle']}';
    }
    if (files.containsKey('sub')) return '$baseUrl$pathPrefix${files['sub']}';

    // 3. Removed Auto-guess to respect explicit null in JSON
    // If we want to support implicit files, we should verify they exist first.
    
    return null;
  }

  String? get thumbnailUrl {
    final baseUrl = AppConfig.baseMediaUrl;
    final pathPrefix = '$cefrLevel/$id/';

    if (files.containsKey('thumbnail')) {
      return '$baseUrl$pathPrefix${files['thumbnail']}';
    }
    for (var entry in files.entries) {
      final val = entry.value.toLowerCase();
      if (val.endsWith('.jpg') ||
          val.endsWith('.png') ||
          val.endsWith('.webp')) {
        return '$baseUrl$pathPrefix${entry.value}';
      }
    }
    return null;
  }
}

class RemoteMediaService {
  static const String _dataUrl = AppConfig.remoteDataUrl;
  static const String _cacheKey = 'remote_videos_cache';

  Future<Map<String, List<RemoteVideo>>> fetchVideos({
    bool forceRefresh = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Try load from cache if not forcing refresh
      if (!forceRefresh && prefs.containsKey(_cacheKey)) {
        final cachedJson = prefs.getString(_cacheKey);
        if (cachedJson != null) {
          try {
            return _parseVideos(json.decode(cachedJson));
          } catch (e) {
            // Cache corrupted, proceed to fetch
            print('Cache corrupted: $e');
          }
        }
      }

      final response = await http.get(Uri.parse(_dataUrl));
      if (response.statusCode == 200) {
        final utf8Body = utf8.decode(response.bodyBytes);
        // Update cache
        await prefs.setString(_cacheKey, utf8Body);

        final decoded = json.decode(utf8Body);
        return _parseVideos(decoded);
      } else {
        throw Exception('Failed to load videos: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching remote videos: $e');
      return {};
    }
  }

  Map<String, List<RemoteVideo>> _parseVideos(dynamic json) {
    if (json is! Map) return {};
    final decoded = json as Map<String, dynamic>;
    final result = <String, List<RemoteVideo>>{};

    decoded.forEach((key, value) {
      if (value is List) {
        try {
          result[key] = value.map((e) => RemoteVideo.fromJson(e)).toList();
        } catch (e) {
          print('Error parsing category $key: $e');
        }
      }
    });
    return result;
  }
}
