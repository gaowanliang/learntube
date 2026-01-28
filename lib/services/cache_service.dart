import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';

class CacheService {
  static const String _progressKey = 'dictation_progress';
  static const String _videoUrlKey = 'cached_video_url';
  static const String _srtUrlKey = 'cached_srt_url';
  static const String _vocabBookKey = 'vocabulary_book';

  // 获取缓存目录
  static Future<Directory> _getCacheDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${appDir.path}/dictation_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  // 生成文件名的哈希值
  static String _generateFileName(String url, String extension) {
    final bytes = utf8.encode(url);
    final digest = md5.convert(bytes);
    return '${digest.toString()}.$extension';
  }

  // 缓存视频文件
  static Future<String?> cacheVideo(String videoUrl) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final fileName = _generateFileName(videoUrl, 'mp4');
      final file = File('${cacheDir.path}/$fileName');

      // 检查文件是否已存在
      if (await file.exists()) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_videoUrlKey, videoUrl);
        return file.path;
      }

      // 下载视频文件
      final response = await http.get(Uri.parse(videoUrl));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_videoUrlKey, videoUrl);

        return file.path;
      }
    } catch (e) {
      print('Error caching video: $e');
    }
    return null;
  }

  // 缓存字幕文件
  static Future<String?> cacheSrt(String srtUrl) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final fileName = _generateFileName(srtUrl, 'srt');
      final file = File('${cacheDir.path}/$fileName');

      // 检查文件是否已存在
      if (await file.exists()) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_srtUrlKey, srtUrl);
        return await file.readAsString(encoding: utf8);
      }

      // 下载字幕文件
      final response = await http.get(Uri.parse(srtUrl));
      if (response.statusCode == 200) {
        String content = utf8.decode(response.bodyBytes);
        
        // Normalize to standard SRT format
        try {
          content = _normalizeToSrt(content);
        } catch (e) {
          print('Error normalizing SRT: $e');
          // If conversion fails, fallback to original content
        }

        await file.writeAsString(content, encoding: utf8);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_srtUrlKey, srtUrl);

        return content;
      }
    } catch (e) {
      print('Error caching SRT: $e');
    }
    return null;
  }

  static String _normalizeToSrt(String rawContent) {
    if (rawContent.isEmpty) return rawContent;
    
    // Remove BOM
    String content = rawContent;
    if (content.codeUnitAt(0) == 65279) {
      content = content.substring(1);
    }
    
    // Normalize newlines
    content = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    final blocks = content.split(RegExp(r'\n\s*\n'));
    final StringBuffer srtBuffer = StringBuffer();
    int counter = 1;

    for (var block in blocks) {
      block = block.trim();
      if (block.isEmpty) continue;
      
      // Skip WebVTT Metadata
      if (block.toUpperCase().startsWith('WEBVTT') || 
          block.startsWith('Kind:') || 
          block.startsWith('Language:') ||
          block.startsWith('NOTE')) {
        continue;
      }

      final lines = block.split('\n');
      String timeLine = '';
      String text = '';
      
      // Regex for timestamp line (supports . and ,)
      final timeRegex = RegExp(r'(\d{2}:\d{2}:\d{2})[.,](\d{3})\s*-->\s*(\d{2}:\d{2}:\d{2})[.,](\d{3})');

      // Check if first line is index or timestamp
      if (RegExp(r'^\d+$').hasMatch(lines[0].trim()) && lines.length > 1 && timeRegex.hasMatch(lines[1])) {
         // Standard SRT format: Index, Time, Text...
         timeLine = lines[1];
         text = lines.sublist(2).join('\n');
      } else if (timeRegex.hasMatch(lines[0])) {
         // VTT format: Time, Text... (Missing index)
         timeLine = lines[0];
         text = lines.sublist(1).join('\n');
      } else {
         // Try finding timestamp line anywhere (fallback)
         int timeIndex = -1;
         for (int i = 0; i < lines.length; i++) {
           if (timeRegex.hasMatch(lines[i])) {
             timeIndex = i;
             break;
           }
         }
         
         if (timeIndex != -1) {
            timeLine = lines[timeIndex];
            text = lines.sublist(timeIndex + 1).join('\n');
         } else {
            // No timestamp found, skip this block
            continue;
         }
      }

      // Reformat timestamp to SRT standard (comma separator)
      final match = timeRegex.firstMatch(timeLine);
      if (match != null) {
          final normalizedTime = '${match.group(1)},${match.group(2)} --> ${match.group(3)},${match.group(4)}';
          
          srtBuffer.writeln(counter++);
          srtBuffer.writeln(normalizedTime);
          srtBuffer.writeln(text);
          srtBuffer.writeln(); 
      }
    }
    
    final result = srtBuffer.toString().trim();
    return result.isNotEmpty ? result : rawContent; // Return original if parsing resulted in empty (safety)
  }

  // 获取缓存的视频路径
  static Future<String?> getCachedVideoPath(String videoUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedUrl = prefs.getString(_videoUrlKey);

      if (cachedUrl == videoUrl) {
        final cacheDir = await _getCacheDirectory();
        final fileName = _generateFileName(videoUrl, 'mp4');
        final file = File('${cacheDir.path}/$fileName');

        if (await file.exists()) {
          return file.path;
        }
      }
    } catch (e) {
      print('Error getting cached video: $e');
    }
    return null;
  }

  // 获取缓存的字幕内容
  static Future<String?> getCachedSrtContent(String srtUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedUrl = prefs.getString(_srtUrlKey);

      if (cachedUrl == srtUrl) {
        final cacheDir = await _getCacheDirectory();
        final fileName = _generateFileName(srtUrl, 'srt');
        final file = File('${cacheDir.path}/$fileName');

        if (await file.exists()) {
          return await file.readAsString(encoding: utf8);
        }
      }
    } catch (e) {
      print('Error getting cached SRT: $e');
    }
    return null;
  }

  // 保存听写进度
  static Future<void> saveProgress(int currentIndex, int totalCount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _progressKey,
        json.encode({
          'currentIndex': currentIndex,
          'totalCount': totalCount,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        }),
      );
      print('@@@@@@@Progress saved: $currentIndex/$totalCount');
    } catch (e) {
      print('@@@@@@@Error saving progress: $e');
    }
  }

  // 获取听写进度
  static Future<Map<String, int>?> getProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final progressString = prefs.getString(_progressKey);

      if (progressString != null) {
        final progressData = json.decode(progressString);
        return {
          'currentIndex': progressData['currentIndex'] as int,
          'totalCount': progressData['totalCount'] as int,
        };
      }
    } catch (e) {
      print('Error getting progress: $e');
    }
    return null;
  }

  // 清除进度
  static Future<void> clearProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_progressKey);
      print('Progress cleared');
    } catch (e) {
      print('Error clearing progress: $e');
    }
  }

  // 清除所有缓存
  static Future<void> clearAllCache() async {
    try {
      final cacheDir = await _getCacheDirectory();
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_videoUrlKey);
      await prefs.remove(_srtUrlKey);
      await prefs.remove(_progressKey);
      await prefs.remove(_vocabBookKey);
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  static Future<List<String>> getVocabularyBook() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_vocabBookKey) ?? [];
    } catch (e) {
      print('Error getting vocabulary book: $e');
    }
    return [];
  }

  static Future<void> addVocabularyEntry(String entry) async {
    final normalized = entry.trim();
    if (normalized.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final entries = prefs.getStringList(_vocabBookKey) ?? [];
      entries.removeWhere((element) => element == normalized);
      entries.insert(0, normalized);
      await prefs.setStringList(_vocabBookKey, entries);
    } catch (e) {
      print('Error updating vocabulary book: $e');
    }
  }
}
