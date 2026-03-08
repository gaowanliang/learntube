import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Vocabularies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get word => text()();
  TextColumn get sentence => text().nullable()();
  TextColumn get translation => text().nullable()();
  TextColumn get sourceVideoTitle => text().nullable()();
  TextColumn get aiAnalysis => text().nullable()();
  IntColumn get timestampMs => integer().nullable()();
  IntColumn get durationMs =>
      integer().nullable()(); // New column for sentence duration
  IntColumn get mediaId => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Medias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get videoUrl => text()();
  TextColumn get subtitleUrl => text()();
  TextColumn get tags =>
      text().nullable()(); // Stored as comma separated string
  TextColumn get cefrLevel => text().nullable()(); // A1, A2, B1...
  RealColumn get score => real().nullable()();
  BoolColumn get isCategorized =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lastSubtitleIndex =>
      integer().withDefault(const Constant(0))(); // Sync progress
  IntColumn get lastPositionMs =>
      integer().withDefault(const Constant(0))(); // Exact position
  IntColumn get durationMs => integer().nullable()(); // Total duration
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class SubtitleTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mediaId => integer()();
  IntColumn get subtitleIndex => integer()();
  TextColumn get originalText => text()(); // Verify match
  TextColumn get translation => text().nullable()();
  TextColumn get aiAnalysis => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {mediaId, subtitleIndex},
  ];
}

class TranslationPractices extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get originalText => text()();
  TextColumn get questionText => text().nullable()();
  TextColumn get userAnswer => text()();
  TextColumn get translationMode => text()(); // "zhToEn" or "enToZh"
  IntColumn get mediaId => integer().nullable()();
  IntColumn get subtitleIndex => integer().nullable()();
  IntColumn get score => integer().nullable()();
  TextColumn get tags => text().nullable()(); // Comma separated tags
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class TranslationChats extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get practiceId => integer()(); // Manually handle FK for simplicity or add .references(TranslationPractices, #id) if compatible
  TextColumn get role => text()(); // "user", "assistant", "system"
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  TextColumn get type => text().withDefault(const Constant('string'))();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Vocabularies, Medias, SubtitleTranslations, TranslationPractices, TranslationChats, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 12; // Increment version

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(medias);
        }
        if (from < 3) {
          await m.addColumn(vocabularies, vocabularies.sourceVideoTitle);
          await m.addColumn(vocabularies, vocabularies.timestampMs);
        }
        if (from < 4) {
          await m.addColumn(vocabularies, vocabularies.mediaId);
        }
        if (from < 5) {
          await m.addColumn(vocabularies, vocabularies.aiAnalysis);
        }
        if (from < 6) {
          await m.createTable(subtitleTranslations);
        }
        if (from < 7) {
          await m.addColumn(vocabularies, vocabularies.durationMs);
        }
        if (from < 8) {
          await m.addColumn(medias, medias.lastSubtitleIndex);
          await m.addColumn(medias, medias.lastPositionMs);
          await m.addColumn(medias, medias.durationMs);
        }
        if (from < 9) {
          await m.createTable(translationPractices);
          await m.createTable(translationChats);
        }
        if (from < 10) {
          await m.addColumn(translationPractices, translationPractices.score);
          await m.addColumn(translationPractices, translationPractices.tags);
        }
        if (from < 11) {
          await m.createTable(appSettings);
        }
        if (from < 12) {
          await m.addColumn(appSettings, appSettings.type);
        }
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'learntube_db');
    // For standard drift without drift_flutter, we would clear use:
    // LazyDatabase(() async {
    //   final dbFolder = await getApplicationDocumentsDirectory();
    //   final file = File(p.join(dbFolder.path, 'db.sqlite'));
    //   return NativeDatabase.createInBackground(file);
    // });
  }
}
