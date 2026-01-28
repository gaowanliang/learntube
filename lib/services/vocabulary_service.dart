import 'package:drift/drift.dart';
import '../core/database/app_database.dart';

class VocabularyService {
  static final VocabularyService _instance = VocabularyService._internal();
  late final AppDatabase _db;

  factory VocabularyService() {
    return _instance;
  }

  VocabularyService._internal() {
    _db = AppDatabase();
  }

  Future<int> addTerm(String word, {String? sentence, String? sourceVideoTitle, int? timestampMs, int? durationMs, int? mediaId}) async {
    // Check if exists
    final exists = await (_db.select(_db.vocabularies)..where((t) => t.word.equals(word))).getSingleOrNull();
    if (exists != null) {
      // Maybe update data if missing
      await (_db.update(_db.vocabularies)..where((t) => t.id.equals(exists.id))).write(
        VocabulariesCompanion(
          sentence: Value(sentence ?? exists.sentence),
          sourceVideoTitle: Value(sourceVideoTitle ?? exists.sourceVideoTitle),
          timestampMs: Value(timestampMs ?? exists.timestampMs),
          durationMs: Value(durationMs ?? exists.durationMs),
          mediaId: Value(mediaId ?? exists.mediaId),
        )
      );
      return exists.id;
    }
    
    return _db.into(_db.vocabularies).insert(
      VocabulariesCompanion(
        word: Value(word),
        sentence: Value(sentence),
        sourceVideoTitle: Value(sourceVideoTitle),
        timestampMs: Value(timestampMs),
        durationMs: Value(durationMs),
        mediaId: Value(mediaId),
      ),
    );
  }

  Future<void> updateTranslation(int id, String translation) async {
    await (_db.update(_db.vocabularies)..where((t) => t.id.equals(id))).write(
      VocabulariesCompanion(translation: Value(translation))
    );
  }

  Future<void> updateAiAnalysis(int id, String analysis) async {
    await (_db.update(_db.vocabularies)..where((t) => t.id.equals(id))).write(
      VocabulariesCompanion(aiAnalysis: Value(analysis))
    );
  }

  Future<Media?> getMedia(int mediaId) async {
    return (_db.select(_db.medias)..where((t) => t.id.equals(mediaId))).getSingleOrNull();
  }

  Future<List<Vocabulary>> getAllTerms() async {
    return (_db.select(_db.vocabularies)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]))
        .get();
  }

  Stream<List<Vocabulary>> watchAllTerms() {
     return (_db.select(_db.vocabularies)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]))
        .watch();
  }

  Stream<Vocabulary?> watchTerm(int id) {
    return (_db.select(_db.vocabularies)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<void> deleteTerm(int id) async {
    await (_db.delete(_db.vocabularies)..where((t) => t.id.equals(id))).go();
  }
}
