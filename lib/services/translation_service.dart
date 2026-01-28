import 'package:drift/drift.dart';
import '../core/database/app_database.dart';

class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  late final AppDatabase _db;

  factory TranslationService() {
    return _instance;
  }

  TranslationService._internal() {
    _db = AppDatabase(); // In real app, consider DI
  }

  Future<int> savePractice({
    required String originalText,
    String? questionText,
    required String userAnswer,
    required String translationMode,
    int? mediaId,
    int? subtitleIndex,
    int? score,
    String? tags,
    required List<Map<String, String>> messages,
  }) async {
    return _db.transaction(() async {
      // 1. Insert Practice
      final practiceId = await _db.into(_db.translationPractices).insert(
        TranslationPracticesCompanion(
          originalText: Value(originalText),
          questionText: Value(questionText),
          userAnswer: Value(userAnswer),
          translationMode: Value(translationMode),
          mediaId: Value(mediaId),
          subtitleIndex: Value(subtitleIndex),
          score: Value(score),
          tags: Value(tags),
        ),
      );

      // 2. Insert Chats
      for (final msg in messages) {
        await _db.into(_db.translationChats).insert(
          TranslationChatsCompanion(
            practiceId: Value(practiceId),
            role: Value(msg['role'] ?? 'unknown'),
            content: Value(msg['content'] ?? ''),
          ),
        );
      }

      return practiceId;
    });
  }
  
  // Method to get history list
  Stream<List<TranslationPractice>> watchHistory() {
      return (_db.select(_db.translationPractices)
        ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]))
        .watch();
  }
  
  // Method to get specific practice details with chats
  Future<TranslationSessionData?> getSessionData(int practiceId) async {
       final practice = await (_db.select(_db.translationPractices)..where((t) => t.id.equals(practiceId))).getSingleOrNull();
       if (practice == null) return null;
       
       final chats = await (_db.select(_db.translationChats)..where((t) => t.practiceId.equals(practiceId))).get();
       
       return TranslationSessionData(practice, chats);
  }

  Future<void> addChatMessage(int practiceId, String role, String content) async {
    await _db.into(_db.translationChats).insert(
      TranslationChatsCompanion(
        practiceId: Value(practiceId),
        role: Value(role),
        content: Value(content),
      ),
    );
  }

  Future<void> deletePractice(int id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.translationChats)
            ..where((t) => t.practiceId.equals(id)))
          .go();
      await (_db.delete(_db.translationPractices)
            ..where((t) => t.id.equals(id)))
          .go();
    });
  }
}

class TranslationSessionData {
    final TranslationPractice practice;
    final List<TranslationChat> chats;
    
    TranslationSessionData(this.practice, this.chats);
}
