import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/database/app_database.dart';
import '../app_config.local.dart';

class MediaService {
  static final MediaService _instance = MediaService._internal();

  factory MediaService() {
    return _instance;
  }

  MediaService._internal();

  AppDatabase _db = AppDatabase();
  final ValueNotifier<Media?> currentMedia = ValueNotifier(null);

  Future<void> reinitializeDatabase() async {
    await _db.close();
    _db = AppDatabase();
    currentMedia.value = null; // Clear current media state
    await restoreLastMedia(); // Restore from the new DB
  }

  Future<void> clearAllData() async {
    await _db.delete(_db.subtitleTranslations).go();
    await _db.delete(_db.vocabularies).go();
    await _db.delete(_db.translationChats).go();
    await _db.delete(_db.translationPractices).go();
    await _db.delete(_db.medias).go();
    currentMedia.value = null;
  }

  void playMedia(Media media) {
    currentMedia.value = media;
    _persistLastMediaId(media.id);
  }

  Future<void> _persistLastMediaId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_played_media_id', id);
  }

  Future<void> restoreLastMedia() async {
    if (currentMedia.value != null) return;
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('last_played_media_id');
    if (id != null) {
      final media = await (_db.select(_db.medias)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (media != null) {
        currentMedia.value = media;
      }
    }
  }

  // Insert or Update a media item
  Future<int> addMedia({
    required String title,
    required String videoUrl,
    required String subtitleUrl,
    String? tags,
    String? cefrLevel,
    double? score,
    int? durationMs,
    bool isCategorized = false,
  }) {
    return _db.into(_db.medias).insert(
          MediasCompanion.insert(
            title: title,
            videoUrl: videoUrl,
            subtitleUrl: subtitleUrl,
            tags: Value(tags),
            cefrLevel: Value(cefrLevel),
            score: Value(score),
            durationMs: Value(durationMs),
            isCategorized: Value(isCategorized),
          ),
        );
  }

  Future<void> updateMedia(Media media) async {
    await _db.transaction(() async {
      await _db.update(_db.medias).replace(media);
      // Sync title to vocabulary entries
      await (_db.update(_db.vocabularies)..where((t) => t.mediaId.equals(media.id))).write(
        VocabulariesCompanion(sourceVideoTitle: Value(media.title)),
      );
    });
  }

  Future<void> updateProgress(int mediaId, int subtitleIndex, {int? positionMs}) {
    return (_db.update(_db.medias)..where((t) => t.id.equals(mediaId))).write(
      MediasCompanion(
        lastSubtitleIndex: Value(subtitleIndex),
        lastPositionMs: positionMs != null ? Value(positionMs) : const Value.absent(),
      ),
    );
  }

  Future<void> saveSubtitleTranslation(int mediaId, int subtitleIndex, String originalText, String translation) {
    return _db.into(_db.subtitleTranslations).insertOnConflictUpdate(
      SubtitleTranslationsCompanion(
        mediaId: Value(mediaId),
        subtitleIndex: Value(subtitleIndex),
        originalText: Value(originalText),
        translation: Value(translation),
      ),
    );
  }

  Future<String?> getSubtitleTranslation(int mediaId, int subtitleIndex) async {
    final record = await (_db.select(_db.subtitleTranslations)
      ..where((t) => t.mediaId.equals(mediaId) & t.subtitleIndex.equals(subtitleIndex)))
      .getSingleOrNull();
    return record?.translation;
  }

  Future<void> deleteMedia(int id) {
    return (_db.delete(_db.medias)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<Media>> watchAllMedias() {
    return _db.select(_db.medias).watch();
  }

  Future<List<Media>> getAllMedias() {
    return _db.select(_db.medias).get();
  }

  Future<Media?> getMediaByUrl(String videoUrl) {
    return (_db.select(_db.medias)..where((t) => t.videoUrl.equals(videoUrl))).getSingleOrNull();
  }

  // Pre-populate with default video if empty
  Future<void> ensureDefaultMedia() async {
    final list = await getAllMedias();
    if (list.isEmpty) {
      await addMedia(
        title: 'Test Video',
        videoUrl: AppConfig.defaultVideoUrl,
        subtitleUrl: AppConfig.defaultSubtitleUrl,
        tags: 'Uncategorized',
        cefrLevel: null,
        isCategorized: false,
      );
    }
  }
}
