// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VocabulariesTable extends Vocabularies
    with TableInfo<$VocabulariesTable, Vocabulary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabulariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentenceMeta = const VerificationMeta(
    'sentence',
  );
  @override
  late final GeneratedColumn<String> sentence = GeneratedColumn<String>(
    'sentence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceVideoTitleMeta = const VerificationMeta(
    'sourceVideoTitle',
  );
  @override
  late final GeneratedColumn<String> sourceVideoTitle = GeneratedColumn<String>(
    'source_video_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiAnalysisMeta = const VerificationMeta(
    'aiAnalysis',
  );
  @override
  late final GeneratedColumn<String> aiAnalysis = GeneratedColumn<String>(
    'ai_analysis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timestampMsMeta = const VerificationMeta(
    'timestampMs',
  );
  @override
  late final GeneratedColumn<int> timestampMs = GeneratedColumn<int>(
    'timestamp_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    word,
    sentence,
    translation,
    sourceVideoTitle,
    aiAnalysis,
    timestampMs,
    durationMs,
    mediaId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocabularies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vocabulary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('sentence')) {
      context.handle(
        _sentenceMeta,
        sentence.isAcceptableOrUnknown(data['sentence']!, _sentenceMeta),
      );
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    }
    if (data.containsKey('source_video_title')) {
      context.handle(
        _sourceVideoTitleMeta,
        sourceVideoTitle.isAcceptableOrUnknown(
          data['source_video_title']!,
          _sourceVideoTitleMeta,
        ),
      );
    }
    if (data.containsKey('ai_analysis')) {
      context.handle(
        _aiAnalysisMeta,
        aiAnalysis.isAcceptableOrUnknown(data['ai_analysis']!, _aiAnalysisMeta),
      );
    }
    if (data.containsKey('timestamp_ms')) {
      context.handle(
        _timestampMsMeta,
        timestampMs.isAcceptableOrUnknown(
          data['timestamp_ms']!,
          _timestampMsMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vocabulary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vocabulary(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      sentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence'],
      ),
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      ),
      sourceVideoTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_video_title'],
      ),
      aiAnalysis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_analysis'],
      ),
      timestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp_ms'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VocabulariesTable createAlias(String alias) {
    return $VocabulariesTable(attachedDatabase, alias);
  }
}

class Vocabulary extends DataClass implements Insertable<Vocabulary> {
  final int id;
  final String word;
  final String? sentence;
  final String? translation;
  final String? sourceVideoTitle;
  final String? aiAnalysis;
  final int? timestampMs;
  final int? durationMs;
  final int? mediaId;
  final DateTime createdAt;
  const Vocabulary({
    required this.id,
    required this.word,
    this.sentence,
    this.translation,
    this.sourceVideoTitle,
    this.aiAnalysis,
    this.timestampMs,
    this.durationMs,
    this.mediaId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word'] = Variable<String>(word);
    if (!nullToAbsent || sentence != null) {
      map['sentence'] = Variable<String>(sentence);
    }
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(translation);
    }
    if (!nullToAbsent || sourceVideoTitle != null) {
      map['source_video_title'] = Variable<String>(sourceVideoTitle);
    }
    if (!nullToAbsent || aiAnalysis != null) {
      map['ai_analysis'] = Variable<String>(aiAnalysis);
    }
    if (!nullToAbsent || timestampMs != null) {
      map['timestamp_ms'] = Variable<int>(timestampMs);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || mediaId != null) {
      map['media_id'] = Variable<int>(mediaId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  VocabulariesCompanion toCompanion(bool nullToAbsent) {
    return VocabulariesCompanion(
      id: Value(id),
      word: Value(word),
      sentence: sentence == null && nullToAbsent
          ? const Value.absent()
          : Value(sentence),
      translation: translation == null && nullToAbsent
          ? const Value.absent()
          : Value(translation),
      sourceVideoTitle: sourceVideoTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceVideoTitle),
      aiAnalysis: aiAnalysis == null && nullToAbsent
          ? const Value.absent()
          : Value(aiAnalysis),
      timestampMs: timestampMs == null && nullToAbsent
          ? const Value.absent()
          : Value(timestampMs),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      mediaId: mediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaId),
      createdAt: Value(createdAt),
    );
  }

  factory Vocabulary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vocabulary(
      id: serializer.fromJson<int>(json['id']),
      word: serializer.fromJson<String>(json['word']),
      sentence: serializer.fromJson<String?>(json['sentence']),
      translation: serializer.fromJson<String?>(json['translation']),
      sourceVideoTitle: serializer.fromJson<String?>(json['sourceVideoTitle']),
      aiAnalysis: serializer.fromJson<String?>(json['aiAnalysis']),
      timestampMs: serializer.fromJson<int?>(json['timestampMs']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      mediaId: serializer.fromJson<int?>(json['mediaId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'word': serializer.toJson<String>(word),
      'sentence': serializer.toJson<String?>(sentence),
      'translation': serializer.toJson<String?>(translation),
      'sourceVideoTitle': serializer.toJson<String?>(sourceVideoTitle),
      'aiAnalysis': serializer.toJson<String?>(aiAnalysis),
      'timestampMs': serializer.toJson<int?>(timestampMs),
      'durationMs': serializer.toJson<int?>(durationMs),
      'mediaId': serializer.toJson<int?>(mediaId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Vocabulary copyWith({
    int? id,
    String? word,
    Value<String?> sentence = const Value.absent(),
    Value<String?> translation = const Value.absent(),
    Value<String?> sourceVideoTitle = const Value.absent(),
    Value<String?> aiAnalysis = const Value.absent(),
    Value<int?> timestampMs = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> mediaId = const Value.absent(),
    DateTime? createdAt,
  }) => Vocabulary(
    id: id ?? this.id,
    word: word ?? this.word,
    sentence: sentence.present ? sentence.value : this.sentence,
    translation: translation.present ? translation.value : this.translation,
    sourceVideoTitle: sourceVideoTitle.present
        ? sourceVideoTitle.value
        : this.sourceVideoTitle,
    aiAnalysis: aiAnalysis.present ? aiAnalysis.value : this.aiAnalysis,
    timestampMs: timestampMs.present ? timestampMs.value : this.timestampMs,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    mediaId: mediaId.present ? mediaId.value : this.mediaId,
    createdAt: createdAt ?? this.createdAt,
  );
  Vocabulary copyWithCompanion(VocabulariesCompanion data) {
    return Vocabulary(
      id: data.id.present ? data.id.value : this.id,
      word: data.word.present ? data.word.value : this.word,
      sentence: data.sentence.present ? data.sentence.value : this.sentence,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      sourceVideoTitle: data.sourceVideoTitle.present
          ? data.sourceVideoTitle.value
          : this.sourceVideoTitle,
      aiAnalysis: data.aiAnalysis.present
          ? data.aiAnalysis.value
          : this.aiAnalysis,
      timestampMs: data.timestampMs.present
          ? data.timestampMs.value
          : this.timestampMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vocabulary(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('sentence: $sentence, ')
          ..write('translation: $translation, ')
          ..write('sourceVideoTitle: $sourceVideoTitle, ')
          ..write('aiAnalysis: $aiAnalysis, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('mediaId: $mediaId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    word,
    sentence,
    translation,
    sourceVideoTitle,
    aiAnalysis,
    timestampMs,
    durationMs,
    mediaId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vocabulary &&
          other.id == this.id &&
          other.word == this.word &&
          other.sentence == this.sentence &&
          other.translation == this.translation &&
          other.sourceVideoTitle == this.sourceVideoTitle &&
          other.aiAnalysis == this.aiAnalysis &&
          other.timestampMs == this.timestampMs &&
          other.durationMs == this.durationMs &&
          other.mediaId == this.mediaId &&
          other.createdAt == this.createdAt);
}

class VocabulariesCompanion extends UpdateCompanion<Vocabulary> {
  final Value<int> id;
  final Value<String> word;
  final Value<String?> sentence;
  final Value<String?> translation;
  final Value<String?> sourceVideoTitle;
  final Value<String?> aiAnalysis;
  final Value<int?> timestampMs;
  final Value<int?> durationMs;
  final Value<int?> mediaId;
  final Value<DateTime> createdAt;
  const VocabulariesCompanion({
    this.id = const Value.absent(),
    this.word = const Value.absent(),
    this.sentence = const Value.absent(),
    this.translation = const Value.absent(),
    this.sourceVideoTitle = const Value.absent(),
    this.aiAnalysis = const Value.absent(),
    this.timestampMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  VocabulariesCompanion.insert({
    this.id = const Value.absent(),
    required String word,
    this.sentence = const Value.absent(),
    this.translation = const Value.absent(),
    this.sourceVideoTitle = const Value.absent(),
    this.aiAnalysis = const Value.absent(),
    this.timestampMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : word = Value(word);
  static Insertable<Vocabulary> custom({
    Expression<int>? id,
    Expression<String>? word,
    Expression<String>? sentence,
    Expression<String>? translation,
    Expression<String>? sourceVideoTitle,
    Expression<String>? aiAnalysis,
    Expression<int>? timestampMs,
    Expression<int>? durationMs,
    Expression<int>? mediaId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (word != null) 'word': word,
      if (sentence != null) 'sentence': sentence,
      if (translation != null) 'translation': translation,
      if (sourceVideoTitle != null) 'source_video_title': sourceVideoTitle,
      if (aiAnalysis != null) 'ai_analysis': aiAnalysis,
      if (timestampMs != null) 'timestamp_ms': timestampMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (mediaId != null) 'media_id': mediaId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  VocabulariesCompanion copyWith({
    Value<int>? id,
    Value<String>? word,
    Value<String?>? sentence,
    Value<String?>? translation,
    Value<String?>? sourceVideoTitle,
    Value<String?>? aiAnalysis,
    Value<int?>? timestampMs,
    Value<int?>? durationMs,
    Value<int?>? mediaId,
    Value<DateTime>? createdAt,
  }) {
    return VocabulariesCompanion(
      id: id ?? this.id,
      word: word ?? this.word,
      sentence: sentence ?? this.sentence,
      translation: translation ?? this.translation,
      sourceVideoTitle: sourceVideoTitle ?? this.sourceVideoTitle,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
      timestampMs: timestampMs ?? this.timestampMs,
      durationMs: durationMs ?? this.durationMs,
      mediaId: mediaId ?? this.mediaId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (sentence.present) {
      map['sentence'] = Variable<String>(sentence.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (sourceVideoTitle.present) {
      map['source_video_title'] = Variable<String>(sourceVideoTitle.value);
    }
    if (aiAnalysis.present) {
      map['ai_analysis'] = Variable<String>(aiAnalysis.value);
    }
    if (timestampMs.present) {
      map['timestamp_ms'] = Variable<int>(timestampMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabulariesCompanion(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('sentence: $sentence, ')
          ..write('translation: $translation, ')
          ..write('sourceVideoTitle: $sourceVideoTitle, ')
          ..write('aiAnalysis: $aiAnalysis, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('mediaId: $mediaId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MediasTable extends Medias with TableInfo<$MediasTable, Media> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoUrlMeta = const VerificationMeta(
    'videoUrl',
  );
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
    'video_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleUrlMeta = const VerificationMeta(
    'subtitleUrl',
  );
  @override
  late final GeneratedColumn<String> subtitleUrl = GeneratedColumn<String>(
    'subtitle_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cefrLevelMeta = const VerificationMeta(
    'cefrLevel',
  );
  @override
  late final GeneratedColumn<String> cefrLevel = GeneratedColumn<String>(
    'cefr_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCategorizedMeta = const VerificationMeta(
    'isCategorized',
  );
  @override
  late final GeneratedColumn<bool> isCategorized = GeneratedColumn<bool>(
    'is_categorized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_categorized" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastSubtitleIndexMeta = const VerificationMeta(
    'lastSubtitleIndex',
  );
  @override
  late final GeneratedColumn<int> lastSubtitleIndex = GeneratedColumn<int>(
    'last_subtitle_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPositionMsMeta = const VerificationMeta(
    'lastPositionMs',
  );
  @override
  late final GeneratedColumn<int> lastPositionMs = GeneratedColumn<int>(
    'last_position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    videoUrl,
    subtitleUrl,
    tags,
    cefrLevel,
    score,
    isCategorized,
    lastSubtitleIndex,
    lastPositionMs,
    durationMs,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Media> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('video_url')) {
      context.handle(
        _videoUrlMeta,
        videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_videoUrlMeta);
    }
    if (data.containsKey('subtitle_url')) {
      context.handle(
        _subtitleUrlMeta,
        subtitleUrl.isAcceptableOrUnknown(
          data['subtitle_url']!,
          _subtitleUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subtitleUrlMeta);
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('cefr_level')) {
      context.handle(
        _cefrLevelMeta,
        cefrLevel.isAcceptableOrUnknown(data['cefr_level']!, _cefrLevelMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('is_categorized')) {
      context.handle(
        _isCategorizedMeta,
        isCategorized.isAcceptableOrUnknown(
          data['is_categorized']!,
          _isCategorizedMeta,
        ),
      );
    }
    if (data.containsKey('last_subtitle_index')) {
      context.handle(
        _lastSubtitleIndexMeta,
        lastSubtitleIndex.isAcceptableOrUnknown(
          data['last_subtitle_index']!,
          _lastSubtitleIndexMeta,
        ),
      );
    }
    if (data.containsKey('last_position_ms')) {
      context.handle(
        _lastPositionMsMeta,
        lastPositionMs.isAcceptableOrUnknown(
          data['last_position_ms']!,
          _lastPositionMsMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Media map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Media(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      videoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_url'],
      )!,
      subtitleUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle_url'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      cefrLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cefr_level'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      ),
      isCategorized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_categorized'],
      )!,
      lastSubtitleIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_subtitle_index'],
      )!,
      lastPositionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_position_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MediasTable createAlias(String alias) {
    return $MediasTable(attachedDatabase, alias);
  }
}

class Media extends DataClass implements Insertable<Media> {
  final int id;
  final String title;
  final String videoUrl;
  final String subtitleUrl;
  final String? tags;
  final String? cefrLevel;
  final double? score;
  final bool isCategorized;
  final int lastSubtitleIndex;
  final int lastPositionMs;
  final int? durationMs;
  final DateTime createdAt;
  const Media({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.subtitleUrl,
    this.tags,
    this.cefrLevel,
    this.score,
    required this.isCategorized,
    required this.lastSubtitleIndex,
    required this.lastPositionMs,
    this.durationMs,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['video_url'] = Variable<String>(videoUrl);
    map['subtitle_url'] = Variable<String>(subtitleUrl);
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || cefrLevel != null) {
      map['cefr_level'] = Variable<String>(cefrLevel);
    }
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<double>(score);
    }
    map['is_categorized'] = Variable<bool>(isCategorized);
    map['last_subtitle_index'] = Variable<int>(lastSubtitleIndex);
    map['last_position_ms'] = Variable<int>(lastPositionMs);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MediasCompanion toCompanion(bool nullToAbsent) {
    return MediasCompanion(
      id: Value(id),
      title: Value(title),
      videoUrl: Value(videoUrl),
      subtitleUrl: Value(subtitleUrl),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      cefrLevel: cefrLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(cefrLevel),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      isCategorized: Value(isCategorized),
      lastSubtitleIndex: Value(lastSubtitleIndex),
      lastPositionMs: Value(lastPositionMs),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      createdAt: Value(createdAt),
    );
  }

  factory Media.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Media(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      videoUrl: serializer.fromJson<String>(json['videoUrl']),
      subtitleUrl: serializer.fromJson<String>(json['subtitleUrl']),
      tags: serializer.fromJson<String?>(json['tags']),
      cefrLevel: serializer.fromJson<String?>(json['cefrLevel']),
      score: serializer.fromJson<double?>(json['score']),
      isCategorized: serializer.fromJson<bool>(json['isCategorized']),
      lastSubtitleIndex: serializer.fromJson<int>(json['lastSubtitleIndex']),
      lastPositionMs: serializer.fromJson<int>(json['lastPositionMs']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'videoUrl': serializer.toJson<String>(videoUrl),
      'subtitleUrl': serializer.toJson<String>(subtitleUrl),
      'tags': serializer.toJson<String?>(tags),
      'cefrLevel': serializer.toJson<String?>(cefrLevel),
      'score': serializer.toJson<double?>(score),
      'isCategorized': serializer.toJson<bool>(isCategorized),
      'lastSubtitleIndex': serializer.toJson<int>(lastSubtitleIndex),
      'lastPositionMs': serializer.toJson<int>(lastPositionMs),
      'durationMs': serializer.toJson<int?>(durationMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Media copyWith({
    int? id,
    String? title,
    String? videoUrl,
    String? subtitleUrl,
    Value<String?> tags = const Value.absent(),
    Value<String?> cefrLevel = const Value.absent(),
    Value<double?> score = const Value.absent(),
    bool? isCategorized,
    int? lastSubtitleIndex,
    int? lastPositionMs,
    Value<int?> durationMs = const Value.absent(),
    DateTime? createdAt,
  }) => Media(
    id: id ?? this.id,
    title: title ?? this.title,
    videoUrl: videoUrl ?? this.videoUrl,
    subtitleUrl: subtitleUrl ?? this.subtitleUrl,
    tags: tags.present ? tags.value : this.tags,
    cefrLevel: cefrLevel.present ? cefrLevel.value : this.cefrLevel,
    score: score.present ? score.value : this.score,
    isCategorized: isCategorized ?? this.isCategorized,
    lastSubtitleIndex: lastSubtitleIndex ?? this.lastSubtitleIndex,
    lastPositionMs: lastPositionMs ?? this.lastPositionMs,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    createdAt: createdAt ?? this.createdAt,
  );
  Media copyWithCompanion(MediasCompanion data) {
    return Media(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      subtitleUrl: data.subtitleUrl.present
          ? data.subtitleUrl.value
          : this.subtitleUrl,
      tags: data.tags.present ? data.tags.value : this.tags,
      cefrLevel: data.cefrLevel.present ? data.cefrLevel.value : this.cefrLevel,
      score: data.score.present ? data.score.value : this.score,
      isCategorized: data.isCategorized.present
          ? data.isCategorized.value
          : this.isCategorized,
      lastSubtitleIndex: data.lastSubtitleIndex.present
          ? data.lastSubtitleIndex.value
          : this.lastSubtitleIndex,
      lastPositionMs: data.lastPositionMs.present
          ? data.lastPositionMs.value
          : this.lastPositionMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Media(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('subtitleUrl: $subtitleUrl, ')
          ..write('tags: $tags, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('score: $score, ')
          ..write('isCategorized: $isCategorized, ')
          ..write('lastSubtitleIndex: $lastSubtitleIndex, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    videoUrl,
    subtitleUrl,
    tags,
    cefrLevel,
    score,
    isCategorized,
    lastSubtitleIndex,
    lastPositionMs,
    durationMs,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Media &&
          other.id == this.id &&
          other.title == this.title &&
          other.videoUrl == this.videoUrl &&
          other.subtitleUrl == this.subtitleUrl &&
          other.tags == this.tags &&
          other.cefrLevel == this.cefrLevel &&
          other.score == this.score &&
          other.isCategorized == this.isCategorized &&
          other.lastSubtitleIndex == this.lastSubtitleIndex &&
          other.lastPositionMs == this.lastPositionMs &&
          other.durationMs == this.durationMs &&
          other.createdAt == this.createdAt);
}

class MediasCompanion extends UpdateCompanion<Media> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> videoUrl;
  final Value<String> subtitleUrl;
  final Value<String?> tags;
  final Value<String?> cefrLevel;
  final Value<double?> score;
  final Value<bool> isCategorized;
  final Value<int> lastSubtitleIndex;
  final Value<int> lastPositionMs;
  final Value<int?> durationMs;
  final Value<DateTime> createdAt;
  const MediasCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.subtitleUrl = const Value.absent(),
    this.tags = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.score = const Value.absent(),
    this.isCategorized = const Value.absent(),
    this.lastSubtitleIndex = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MediasCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String videoUrl,
    required String subtitleUrl,
    this.tags = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.score = const Value.absent(),
    this.isCategorized = const Value.absent(),
    this.lastSubtitleIndex = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       videoUrl = Value(videoUrl),
       subtitleUrl = Value(subtitleUrl);
  static Insertable<Media> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? videoUrl,
    Expression<String>? subtitleUrl,
    Expression<String>? tags,
    Expression<String>? cefrLevel,
    Expression<double>? score,
    Expression<bool>? isCategorized,
    Expression<int>? lastSubtitleIndex,
    Expression<int>? lastPositionMs,
    Expression<int>? durationMs,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (videoUrl != null) 'video_url': videoUrl,
      if (subtitleUrl != null) 'subtitle_url': subtitleUrl,
      if (tags != null) 'tags': tags,
      if (cefrLevel != null) 'cefr_level': cefrLevel,
      if (score != null) 'score': score,
      if (isCategorized != null) 'is_categorized': isCategorized,
      if (lastSubtitleIndex != null) 'last_subtitle_index': lastSubtitleIndex,
      if (lastPositionMs != null) 'last_position_ms': lastPositionMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MediasCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? videoUrl,
    Value<String>? subtitleUrl,
    Value<String?>? tags,
    Value<String?>? cefrLevel,
    Value<double?>? score,
    Value<bool>? isCategorized,
    Value<int>? lastSubtitleIndex,
    Value<int>? lastPositionMs,
    Value<int?>? durationMs,
    Value<DateTime>? createdAt,
  }) {
    return MediasCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      videoUrl: videoUrl ?? this.videoUrl,
      subtitleUrl: subtitleUrl ?? this.subtitleUrl,
      tags: tags ?? this.tags,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      score: score ?? this.score,
      isCategorized: isCategorized ?? this.isCategorized,
      lastSubtitleIndex: lastSubtitleIndex ?? this.lastSubtitleIndex,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      durationMs: durationMs ?? this.durationMs,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (subtitleUrl.present) {
      map['subtitle_url'] = Variable<String>(subtitleUrl.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (cefrLevel.present) {
      map['cefr_level'] = Variable<String>(cefrLevel.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (isCategorized.present) {
      map['is_categorized'] = Variable<bool>(isCategorized.value);
    }
    if (lastSubtitleIndex.present) {
      map['last_subtitle_index'] = Variable<int>(lastSubtitleIndex.value);
    }
    if (lastPositionMs.present) {
      map['last_position_ms'] = Variable<int>(lastPositionMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediasCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('subtitleUrl: $subtitleUrl, ')
          ..write('tags: $tags, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('score: $score, ')
          ..write('isCategorized: $isCategorized, ')
          ..write('lastSubtitleIndex: $lastSubtitleIndex, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SubtitleTranslationsTable extends SubtitleTranslations
    with TableInfo<$SubtitleTranslationsTable, SubtitleTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubtitleTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleIndexMeta = const VerificationMeta(
    'subtitleIndex',
  );
  @override
  late final GeneratedColumn<int> subtitleIndex = GeneratedColumn<int>(
    'subtitle_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalTextMeta = const VerificationMeta(
    'originalText',
  );
  @override
  late final GeneratedColumn<String> originalText = GeneratedColumn<String>(
    'original_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiAnalysisMeta = const VerificationMeta(
    'aiAnalysis',
  );
  @override
  late final GeneratedColumn<String> aiAnalysis = GeneratedColumn<String>(
    'ai_analysis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mediaId,
    subtitleIndex,
    originalText,
    translation,
    aiAnalysis,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subtitle_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubtitleTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('subtitle_index')) {
      context.handle(
        _subtitleIndexMeta,
        subtitleIndex.isAcceptableOrUnknown(
          data['subtitle_index']!,
          _subtitleIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subtitleIndexMeta);
    }
    if (data.containsKey('original_text')) {
      context.handle(
        _originalTextMeta,
        originalText.isAcceptableOrUnknown(
          data['original_text']!,
          _originalTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalTextMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    }
    if (data.containsKey('ai_analysis')) {
      context.handle(
        _aiAnalysisMeta,
        aiAnalysis.isAcceptableOrUnknown(data['ai_analysis']!, _aiAnalysisMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {mediaId, subtitleIndex},
  ];
  @override
  SubtitleTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubtitleTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      )!,
      subtitleIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtitle_index'],
      )!,
      originalText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_text'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      ),
      aiAnalysis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_analysis'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SubtitleTranslationsTable createAlias(String alias) {
    return $SubtitleTranslationsTable(attachedDatabase, alias);
  }
}

class SubtitleTranslation extends DataClass
    implements Insertable<SubtitleTranslation> {
  final int id;
  final int mediaId;
  final int subtitleIndex;
  final String originalText;
  final String? translation;
  final String? aiAnalysis;
  final DateTime updatedAt;
  const SubtitleTranslation({
    required this.id,
    required this.mediaId,
    required this.subtitleIndex,
    required this.originalText,
    this.translation,
    this.aiAnalysis,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['media_id'] = Variable<int>(mediaId);
    map['subtitle_index'] = Variable<int>(subtitleIndex);
    map['original_text'] = Variable<String>(originalText);
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(translation);
    }
    if (!nullToAbsent || aiAnalysis != null) {
      map['ai_analysis'] = Variable<String>(aiAnalysis);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SubtitleTranslationsCompanion toCompanion(bool nullToAbsent) {
    return SubtitleTranslationsCompanion(
      id: Value(id),
      mediaId: Value(mediaId),
      subtitleIndex: Value(subtitleIndex),
      originalText: Value(originalText),
      translation: translation == null && nullToAbsent
          ? const Value.absent()
          : Value(translation),
      aiAnalysis: aiAnalysis == null && nullToAbsent
          ? const Value.absent()
          : Value(aiAnalysis),
      updatedAt: Value(updatedAt),
    );
  }

  factory SubtitleTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubtitleTranslation(
      id: serializer.fromJson<int>(json['id']),
      mediaId: serializer.fromJson<int>(json['mediaId']),
      subtitleIndex: serializer.fromJson<int>(json['subtitleIndex']),
      originalText: serializer.fromJson<String>(json['originalText']),
      translation: serializer.fromJson<String?>(json['translation']),
      aiAnalysis: serializer.fromJson<String?>(json['aiAnalysis']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mediaId': serializer.toJson<int>(mediaId),
      'subtitleIndex': serializer.toJson<int>(subtitleIndex),
      'originalText': serializer.toJson<String>(originalText),
      'translation': serializer.toJson<String?>(translation),
      'aiAnalysis': serializer.toJson<String?>(aiAnalysis),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SubtitleTranslation copyWith({
    int? id,
    int? mediaId,
    int? subtitleIndex,
    String? originalText,
    Value<String?> translation = const Value.absent(),
    Value<String?> aiAnalysis = const Value.absent(),
    DateTime? updatedAt,
  }) => SubtitleTranslation(
    id: id ?? this.id,
    mediaId: mediaId ?? this.mediaId,
    subtitleIndex: subtitleIndex ?? this.subtitleIndex,
    originalText: originalText ?? this.originalText,
    translation: translation.present ? translation.value : this.translation,
    aiAnalysis: aiAnalysis.present ? aiAnalysis.value : this.aiAnalysis,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SubtitleTranslation copyWithCompanion(SubtitleTranslationsCompanion data) {
    return SubtitleTranslation(
      id: data.id.present ? data.id.value : this.id,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      subtitleIndex: data.subtitleIndex.present
          ? data.subtitleIndex.value
          : this.subtitleIndex,
      originalText: data.originalText.present
          ? data.originalText.value
          : this.originalText,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      aiAnalysis: data.aiAnalysis.present
          ? data.aiAnalysis.value
          : this.aiAnalysis,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubtitleTranslation(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('subtitleIndex: $subtitleIndex, ')
          ..write('originalText: $originalText, ')
          ..write('translation: $translation, ')
          ..write('aiAnalysis: $aiAnalysis, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mediaId,
    subtitleIndex,
    originalText,
    translation,
    aiAnalysis,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubtitleTranslation &&
          other.id == this.id &&
          other.mediaId == this.mediaId &&
          other.subtitleIndex == this.subtitleIndex &&
          other.originalText == this.originalText &&
          other.translation == this.translation &&
          other.aiAnalysis == this.aiAnalysis &&
          other.updatedAt == this.updatedAt);
}

class SubtitleTranslationsCompanion
    extends UpdateCompanion<SubtitleTranslation> {
  final Value<int> id;
  final Value<int> mediaId;
  final Value<int> subtitleIndex;
  final Value<String> originalText;
  final Value<String?> translation;
  final Value<String?> aiAnalysis;
  final Value<DateTime> updatedAt;
  const SubtitleTranslationsCompanion({
    this.id = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.subtitleIndex = const Value.absent(),
    this.originalText = const Value.absent(),
    this.translation = const Value.absent(),
    this.aiAnalysis = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SubtitleTranslationsCompanion.insert({
    this.id = const Value.absent(),
    required int mediaId,
    required int subtitleIndex,
    required String originalText,
    this.translation = const Value.absent(),
    this.aiAnalysis = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : mediaId = Value(mediaId),
       subtitleIndex = Value(subtitleIndex),
       originalText = Value(originalText);
  static Insertable<SubtitleTranslation> custom({
    Expression<int>? id,
    Expression<int>? mediaId,
    Expression<int>? subtitleIndex,
    Expression<String>? originalText,
    Expression<String>? translation,
    Expression<String>? aiAnalysis,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mediaId != null) 'media_id': mediaId,
      if (subtitleIndex != null) 'subtitle_index': subtitleIndex,
      if (originalText != null) 'original_text': originalText,
      if (translation != null) 'translation': translation,
      if (aiAnalysis != null) 'ai_analysis': aiAnalysis,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SubtitleTranslationsCompanion copyWith({
    Value<int>? id,
    Value<int>? mediaId,
    Value<int>? subtitleIndex,
    Value<String>? originalText,
    Value<String?>? translation,
    Value<String?>? aiAnalysis,
    Value<DateTime>? updatedAt,
  }) {
    return SubtitleTranslationsCompanion(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      subtitleIndex: subtitleIndex ?? this.subtitleIndex,
      originalText: originalText ?? this.originalText,
      translation: translation ?? this.translation,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (subtitleIndex.present) {
      map['subtitle_index'] = Variable<int>(subtitleIndex.value);
    }
    if (originalText.present) {
      map['original_text'] = Variable<String>(originalText.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (aiAnalysis.present) {
      map['ai_analysis'] = Variable<String>(aiAnalysis.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubtitleTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('subtitleIndex: $subtitleIndex, ')
          ..write('originalText: $originalText, ')
          ..write('translation: $translation, ')
          ..write('aiAnalysis: $aiAnalysis, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TranslationPracticesTable extends TranslationPractices
    with TableInfo<$TranslationPracticesTable, TranslationPractice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationPracticesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _originalTextMeta = const VerificationMeta(
    'originalText',
  );
  @override
  late final GeneratedColumn<String> originalText = GeneratedColumn<String>(
    'original_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionTextMeta = const VerificationMeta(
    'questionText',
  );
  @override
  late final GeneratedColumn<String> questionText = GeneratedColumn<String>(
    'question_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAnswerMeta = const VerificationMeta(
    'userAnswer',
  );
  @override
  late final GeneratedColumn<String> userAnswer = GeneratedColumn<String>(
    'user_answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationModeMeta = const VerificationMeta(
    'translationMode',
  );
  @override
  late final GeneratedColumn<String> translationMode = GeneratedColumn<String>(
    'translation_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<int> mediaId = GeneratedColumn<int>(
    'media_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtitleIndexMeta = const VerificationMeta(
    'subtitleIndex',
  );
  @override
  late final GeneratedColumn<int> subtitleIndex = GeneratedColumn<int>(
    'subtitle_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    originalText,
    questionText,
    userAnswer,
    translationMode,
    mediaId,
    subtitleIndex,
    score,
    tags,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translation_practices';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranslationPractice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('original_text')) {
      context.handle(
        _originalTextMeta,
        originalText.isAcceptableOrUnknown(
          data['original_text']!,
          _originalTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalTextMeta);
    }
    if (data.containsKey('question_text')) {
      context.handle(
        _questionTextMeta,
        questionText.isAcceptableOrUnknown(
          data['question_text']!,
          _questionTextMeta,
        ),
      );
    }
    if (data.containsKey('user_answer')) {
      context.handle(
        _userAnswerMeta,
        userAnswer.isAcceptableOrUnknown(data['user_answer']!, _userAnswerMeta),
      );
    } else if (isInserting) {
      context.missing(_userAnswerMeta);
    }
    if (data.containsKey('translation_mode')) {
      context.handle(
        _translationModeMeta,
        translationMode.isAcceptableOrUnknown(
          data['translation_mode']!,
          _translationModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationModeMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('subtitle_index')) {
      context.handle(
        _subtitleIndexMeta,
        subtitleIndex.isAcceptableOrUnknown(
          data['subtitle_index']!,
          _subtitleIndexMeta,
        ),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TranslationPractice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranslationPractice(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      originalText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_text'],
      )!,
      questionText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_text'],
      ),
      userAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answer'],
      )!,
      translationMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_mode'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_id'],
      ),
      subtitleIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtitle_index'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TranslationPracticesTable createAlias(String alias) {
    return $TranslationPracticesTable(attachedDatabase, alias);
  }
}

class TranslationPractice extends DataClass
    implements Insertable<TranslationPractice> {
  final int id;
  final String originalText;
  final String? questionText;
  final String userAnswer;
  final String translationMode;
  final int? mediaId;
  final int? subtitleIndex;
  final int? score;
  final String? tags;
  final DateTime createdAt;
  const TranslationPractice({
    required this.id,
    required this.originalText,
    this.questionText,
    required this.userAnswer,
    required this.translationMode,
    this.mediaId,
    this.subtitleIndex,
    this.score,
    this.tags,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['original_text'] = Variable<String>(originalText);
    if (!nullToAbsent || questionText != null) {
      map['question_text'] = Variable<String>(questionText);
    }
    map['user_answer'] = Variable<String>(userAnswer);
    map['translation_mode'] = Variable<String>(translationMode);
    if (!nullToAbsent || mediaId != null) {
      map['media_id'] = Variable<int>(mediaId);
    }
    if (!nullToAbsent || subtitleIndex != null) {
      map['subtitle_index'] = Variable<int>(subtitleIndex);
    }
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<int>(score);
    }
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TranslationPracticesCompanion toCompanion(bool nullToAbsent) {
    return TranslationPracticesCompanion(
      id: Value(id),
      originalText: Value(originalText),
      questionText: questionText == null && nullToAbsent
          ? const Value.absent()
          : Value(questionText),
      userAnswer: Value(userAnswer),
      translationMode: Value(translationMode),
      mediaId: mediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaId),
      subtitleIndex: subtitleIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitleIndex),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      createdAt: Value(createdAt),
    );
  }

  factory TranslationPractice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranslationPractice(
      id: serializer.fromJson<int>(json['id']),
      originalText: serializer.fromJson<String>(json['originalText']),
      questionText: serializer.fromJson<String?>(json['questionText']),
      userAnswer: serializer.fromJson<String>(json['userAnswer']),
      translationMode: serializer.fromJson<String>(json['translationMode']),
      mediaId: serializer.fromJson<int?>(json['mediaId']),
      subtitleIndex: serializer.fromJson<int?>(json['subtitleIndex']),
      score: serializer.fromJson<int?>(json['score']),
      tags: serializer.fromJson<String?>(json['tags']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'originalText': serializer.toJson<String>(originalText),
      'questionText': serializer.toJson<String?>(questionText),
      'userAnswer': serializer.toJson<String>(userAnswer),
      'translationMode': serializer.toJson<String>(translationMode),
      'mediaId': serializer.toJson<int?>(mediaId),
      'subtitleIndex': serializer.toJson<int?>(subtitleIndex),
      'score': serializer.toJson<int?>(score),
      'tags': serializer.toJson<String?>(tags),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TranslationPractice copyWith({
    int? id,
    String? originalText,
    Value<String?> questionText = const Value.absent(),
    String? userAnswer,
    String? translationMode,
    Value<int?> mediaId = const Value.absent(),
    Value<int?> subtitleIndex = const Value.absent(),
    Value<int?> score = const Value.absent(),
    Value<String?> tags = const Value.absent(),
    DateTime? createdAt,
  }) => TranslationPractice(
    id: id ?? this.id,
    originalText: originalText ?? this.originalText,
    questionText: questionText.present ? questionText.value : this.questionText,
    userAnswer: userAnswer ?? this.userAnswer,
    translationMode: translationMode ?? this.translationMode,
    mediaId: mediaId.present ? mediaId.value : this.mediaId,
    subtitleIndex: subtitleIndex.present
        ? subtitleIndex.value
        : this.subtitleIndex,
    score: score.present ? score.value : this.score,
    tags: tags.present ? tags.value : this.tags,
    createdAt: createdAt ?? this.createdAt,
  );
  TranslationPractice copyWithCompanion(TranslationPracticesCompanion data) {
    return TranslationPractice(
      id: data.id.present ? data.id.value : this.id,
      originalText: data.originalText.present
          ? data.originalText.value
          : this.originalText,
      questionText: data.questionText.present
          ? data.questionText.value
          : this.questionText,
      userAnswer: data.userAnswer.present
          ? data.userAnswer.value
          : this.userAnswer,
      translationMode: data.translationMode.present
          ? data.translationMode.value
          : this.translationMode,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      subtitleIndex: data.subtitleIndex.present
          ? data.subtitleIndex.value
          : this.subtitleIndex,
      score: data.score.present ? data.score.value : this.score,
      tags: data.tags.present ? data.tags.value : this.tags,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationPractice(')
          ..write('id: $id, ')
          ..write('originalText: $originalText, ')
          ..write('questionText: $questionText, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('translationMode: $translationMode, ')
          ..write('mediaId: $mediaId, ')
          ..write('subtitleIndex: $subtitleIndex, ')
          ..write('score: $score, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    originalText,
    questionText,
    userAnswer,
    translationMode,
    mediaId,
    subtitleIndex,
    score,
    tags,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranslationPractice &&
          other.id == this.id &&
          other.originalText == this.originalText &&
          other.questionText == this.questionText &&
          other.userAnswer == this.userAnswer &&
          other.translationMode == this.translationMode &&
          other.mediaId == this.mediaId &&
          other.subtitleIndex == this.subtitleIndex &&
          other.score == this.score &&
          other.tags == this.tags &&
          other.createdAt == this.createdAt);
}

class TranslationPracticesCompanion
    extends UpdateCompanion<TranslationPractice> {
  final Value<int> id;
  final Value<String> originalText;
  final Value<String?> questionText;
  final Value<String> userAnswer;
  final Value<String> translationMode;
  final Value<int?> mediaId;
  final Value<int?> subtitleIndex;
  final Value<int?> score;
  final Value<String?> tags;
  final Value<DateTime> createdAt;
  const TranslationPracticesCompanion({
    this.id = const Value.absent(),
    this.originalText = const Value.absent(),
    this.questionText = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.translationMode = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.subtitleIndex = const Value.absent(),
    this.score = const Value.absent(),
    this.tags = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TranslationPracticesCompanion.insert({
    this.id = const Value.absent(),
    required String originalText,
    this.questionText = const Value.absent(),
    required String userAnswer,
    required String translationMode,
    this.mediaId = const Value.absent(),
    this.subtitleIndex = const Value.absent(),
    this.score = const Value.absent(),
    this.tags = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : originalText = Value(originalText),
       userAnswer = Value(userAnswer),
       translationMode = Value(translationMode);
  static Insertable<TranslationPractice> custom({
    Expression<int>? id,
    Expression<String>? originalText,
    Expression<String>? questionText,
    Expression<String>? userAnswer,
    Expression<String>? translationMode,
    Expression<int>? mediaId,
    Expression<int>? subtitleIndex,
    Expression<int>? score,
    Expression<String>? tags,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (originalText != null) 'original_text': originalText,
      if (questionText != null) 'question_text': questionText,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (translationMode != null) 'translation_mode': translationMode,
      if (mediaId != null) 'media_id': mediaId,
      if (subtitleIndex != null) 'subtitle_index': subtitleIndex,
      if (score != null) 'score': score,
      if (tags != null) 'tags': tags,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TranslationPracticesCompanion copyWith({
    Value<int>? id,
    Value<String>? originalText,
    Value<String?>? questionText,
    Value<String>? userAnswer,
    Value<String>? translationMode,
    Value<int?>? mediaId,
    Value<int?>? subtitleIndex,
    Value<int?>? score,
    Value<String?>? tags,
    Value<DateTime>? createdAt,
  }) {
    return TranslationPracticesCompanion(
      id: id ?? this.id,
      originalText: originalText ?? this.originalText,
      questionText: questionText ?? this.questionText,
      userAnswer: userAnswer ?? this.userAnswer,
      translationMode: translationMode ?? this.translationMode,
      mediaId: mediaId ?? this.mediaId,
      subtitleIndex: subtitleIndex ?? this.subtitleIndex,
      score: score ?? this.score,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (originalText.present) {
      map['original_text'] = Variable<String>(originalText.value);
    }
    if (questionText.present) {
      map['question_text'] = Variable<String>(questionText.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<String>(userAnswer.value);
    }
    if (translationMode.present) {
      map['translation_mode'] = Variable<String>(translationMode.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<int>(mediaId.value);
    }
    if (subtitleIndex.present) {
      map['subtitle_index'] = Variable<int>(subtitleIndex.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationPracticesCompanion(')
          ..write('id: $id, ')
          ..write('originalText: $originalText, ')
          ..write('questionText: $questionText, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('translationMode: $translationMode, ')
          ..write('mediaId: $mediaId, ')
          ..write('subtitleIndex: $subtitleIndex, ')
          ..write('score: $score, ')
          ..write('tags: $tags, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TranslationChatsTable extends TranslationChats
    with TableInfo<$TranslationChatsTable, TranslationChat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationChatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _practiceIdMeta = const VerificationMeta(
    'practiceId',
  );
  @override
  late final GeneratedColumn<int> practiceId = GeneratedColumn<int>(
    'practice_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    practiceId,
    role,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translation_chats';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranslationChat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('practice_id')) {
      context.handle(
        _practiceIdMeta,
        practiceId.isAcceptableOrUnknown(data['practice_id']!, _practiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_practiceIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TranslationChat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranslationChat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      practiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}practice_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TranslationChatsTable createAlias(String alias) {
    return $TranslationChatsTable(attachedDatabase, alias);
  }
}

class TranslationChat extends DataClass implements Insertable<TranslationChat> {
  final int id;
  final int practiceId;
  final String role;
  final String content;
  final DateTime createdAt;
  const TranslationChat({
    required this.id,
    required this.practiceId,
    required this.role,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['practice_id'] = Variable<int>(practiceId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TranslationChatsCompanion toCompanion(bool nullToAbsent) {
    return TranslationChatsCompanion(
      id: Value(id),
      practiceId: Value(practiceId),
      role: Value(role),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory TranslationChat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranslationChat(
      id: serializer.fromJson<int>(json['id']),
      practiceId: serializer.fromJson<int>(json['practiceId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'practiceId': serializer.toJson<int>(practiceId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TranslationChat copyWith({
    int? id,
    int? practiceId,
    String? role,
    String? content,
    DateTime? createdAt,
  }) => TranslationChat(
    id: id ?? this.id,
    practiceId: practiceId ?? this.practiceId,
    role: role ?? this.role,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  TranslationChat copyWithCompanion(TranslationChatsCompanion data) {
    return TranslationChat(
      id: data.id.present ? data.id.value : this.id,
      practiceId: data.practiceId.present
          ? data.practiceId.value
          : this.practiceId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationChat(')
          ..write('id: $id, ')
          ..write('practiceId: $practiceId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, practiceId, role, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranslationChat &&
          other.id == this.id &&
          other.practiceId == this.practiceId &&
          other.role == this.role &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class TranslationChatsCompanion extends UpdateCompanion<TranslationChat> {
  final Value<int> id;
  final Value<int> practiceId;
  final Value<String> role;
  final Value<String> content;
  final Value<DateTime> createdAt;
  const TranslationChatsCompanion({
    this.id = const Value.absent(),
    this.practiceId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TranslationChatsCompanion.insert({
    this.id = const Value.absent(),
    required int practiceId,
    required String role,
    required String content,
    this.createdAt = const Value.absent(),
  }) : practiceId = Value(practiceId),
       role = Value(role),
       content = Value(content);
  static Insertable<TranslationChat> custom({
    Expression<int>? id,
    Expression<int>? practiceId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (practiceId != null) 'practice_id': practiceId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TranslationChatsCompanion copyWith({
    Value<int>? id,
    Value<int>? practiceId,
    Value<String>? role,
    Value<String>? content,
    Value<DateTime>? createdAt,
  }) {
    return TranslationChatsCompanion(
      id: id ?? this.id,
      practiceId: practiceId ?? this.practiceId,
      role: role ?? this.role,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (practiceId.present) {
      map['practice_id'] = Variable<int>(practiceId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationChatsCompanion(')
          ..write('id: $id, ')
          ..write('practiceId: $practiceId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('string'),
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, type];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  final String type;
  const AppSetting({
    required this.key,
    required this.value,
    required this.type,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['type'] = Variable<String>(type);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      type: Value(type),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      type: serializer.fromJson<String>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'type': serializer.toJson<String>(type),
    };
  }

  AppSetting copyWith({String? key, String? value, String? type}) => AppSetting(
    key: key ?? this.key,
    value: value ?? this.value,
    type: type ?? this.type,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value &&
          other.type == this.type);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<String> type;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<String>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<String>? type,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VocabulariesTable vocabularies = $VocabulariesTable(this);
  late final $MediasTable medias = $MediasTable(this);
  late final $SubtitleTranslationsTable subtitleTranslations =
      $SubtitleTranslationsTable(this);
  late final $TranslationPracticesTable translationPractices =
      $TranslationPracticesTable(this);
  late final $TranslationChatsTable translationChats = $TranslationChatsTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vocabularies,
    medias,
    subtitleTranslations,
    translationPractices,
    translationChats,
    appSettings,
  ];
}

typedef $$VocabulariesTableCreateCompanionBuilder =
    VocabulariesCompanion Function({
      Value<int> id,
      required String word,
      Value<String?> sentence,
      Value<String?> translation,
      Value<String?> sourceVideoTitle,
      Value<String?> aiAnalysis,
      Value<int?> timestampMs,
      Value<int?> durationMs,
      Value<int?> mediaId,
      Value<DateTime> createdAt,
    });
typedef $$VocabulariesTableUpdateCompanionBuilder =
    VocabulariesCompanion Function({
      Value<int> id,
      Value<String> word,
      Value<String?> sentence,
      Value<String?> translation,
      Value<String?> sourceVideoTitle,
      Value<String?> aiAnalysis,
      Value<int?> timestampMs,
      Value<int?> durationMs,
      Value<int?> mediaId,
      Value<DateTime> createdAt,
    });

class $$VocabulariesTableFilterComposer
    extends Composer<_$AppDatabase, $VocabulariesTable> {
  $$VocabulariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceVideoTitle => $composableBuilder(
    column: $table.sourceVideoTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiAnalysis => $composableBuilder(
    column: $table.aiAnalysis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VocabulariesTableOrderingComposer
    extends Composer<_$AppDatabase, $VocabulariesTable> {
  $$VocabulariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceVideoTitle => $composableBuilder(
    column: $table.sourceVideoTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiAnalysis => $composableBuilder(
    column: $table.aiAnalysis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VocabulariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VocabulariesTable> {
  $$VocabulariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get sentence =>
      $composableBuilder(column: $table.sentence, builder: (column) => column);

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceVideoTitle => $composableBuilder(
    column: $table.sourceVideoTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiAnalysis => $composableBuilder(
    column: $table.aiAnalysis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$VocabulariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VocabulariesTable,
          Vocabulary,
          $$VocabulariesTableFilterComposer,
          $$VocabulariesTableOrderingComposer,
          $$VocabulariesTableAnnotationComposer,
          $$VocabulariesTableCreateCompanionBuilder,
          $$VocabulariesTableUpdateCompanionBuilder,
          (
            Vocabulary,
            BaseReferences<_$AppDatabase, $VocabulariesTable, Vocabulary>,
          ),
          Vocabulary,
          PrefetchHooks Function()
        > {
  $$VocabulariesTableTableManager(_$AppDatabase db, $VocabulariesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VocabulariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VocabulariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VocabulariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<String?> sentence = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> sourceVideoTitle = const Value.absent(),
                Value<String?> aiAnalysis = const Value.absent(),
                Value<int?> timestampMs = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> mediaId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => VocabulariesCompanion(
                id: id,
                word: word,
                sentence: sentence,
                translation: translation,
                sourceVideoTitle: sourceVideoTitle,
                aiAnalysis: aiAnalysis,
                timestampMs: timestampMs,
                durationMs: durationMs,
                mediaId: mediaId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String word,
                Value<String?> sentence = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> sourceVideoTitle = const Value.absent(),
                Value<String?> aiAnalysis = const Value.absent(),
                Value<int?> timestampMs = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> mediaId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => VocabulariesCompanion.insert(
                id: id,
                word: word,
                sentence: sentence,
                translation: translation,
                sourceVideoTitle: sourceVideoTitle,
                aiAnalysis: aiAnalysis,
                timestampMs: timestampMs,
                durationMs: durationMs,
                mediaId: mediaId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VocabulariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VocabulariesTable,
      Vocabulary,
      $$VocabulariesTableFilterComposer,
      $$VocabulariesTableOrderingComposer,
      $$VocabulariesTableAnnotationComposer,
      $$VocabulariesTableCreateCompanionBuilder,
      $$VocabulariesTableUpdateCompanionBuilder,
      (
        Vocabulary,
        BaseReferences<_$AppDatabase, $VocabulariesTable, Vocabulary>,
      ),
      Vocabulary,
      PrefetchHooks Function()
    >;
typedef $$MediasTableCreateCompanionBuilder =
    MediasCompanion Function({
      Value<int> id,
      required String title,
      required String videoUrl,
      required String subtitleUrl,
      Value<String?> tags,
      Value<String?> cefrLevel,
      Value<double?> score,
      Value<bool> isCategorized,
      Value<int> lastSubtitleIndex,
      Value<int> lastPositionMs,
      Value<int?> durationMs,
      Value<DateTime> createdAt,
    });
typedef $$MediasTableUpdateCompanionBuilder =
    MediasCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> videoUrl,
      Value<String> subtitleUrl,
      Value<String?> tags,
      Value<String?> cefrLevel,
      Value<double?> score,
      Value<bool> isCategorized,
      Value<int> lastSubtitleIndex,
      Value<int> lastPositionMs,
      Value<int?> durationMs,
      Value<DateTime> createdAt,
    });

class $$MediasTableFilterComposer
    extends Composer<_$AppDatabase, $MediasTable> {
  $$MediasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitleUrl => $composableBuilder(
    column: $table.subtitleUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCategorized => $composableBuilder(
    column: $table.isCategorized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSubtitleIndex => $composableBuilder(
    column: $table.lastSubtitleIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MediasTableOrderingComposer
    extends Composer<_$AppDatabase, $MediasTable> {
  $$MediasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitleUrl => $composableBuilder(
    column: $table.subtitleUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCategorized => $composableBuilder(
    column: $table.isCategorized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSubtitleIndex => $composableBuilder(
    column: $table.lastSubtitleIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediasTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediasTable> {
  $$MediasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get videoUrl =>
      $composableBuilder(column: $table.videoUrl, builder: (column) => column);

  GeneratedColumn<String> get subtitleUrl => $composableBuilder(
    column: $table.subtitleUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get cefrLevel =>
      $composableBuilder(column: $table.cefrLevel, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<bool> get isCategorized => $composableBuilder(
    column: $table.isCategorized,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSubtitleIndex => $composableBuilder(
    column: $table.lastSubtitleIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MediasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediasTable,
          Media,
          $$MediasTableFilterComposer,
          $$MediasTableOrderingComposer,
          $$MediasTableAnnotationComposer,
          $$MediasTableCreateCompanionBuilder,
          $$MediasTableUpdateCompanionBuilder,
          (Media, BaseReferences<_$AppDatabase, $MediasTable, Media>),
          Media,
          PrefetchHooks Function()
        > {
  $$MediasTableTableManager(_$AppDatabase db, $MediasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> videoUrl = const Value.absent(),
                Value<String> subtitleUrl = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> cefrLevel = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<bool> isCategorized = const Value.absent(),
                Value<int> lastSubtitleIndex = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MediasCompanion(
                id: id,
                title: title,
                videoUrl: videoUrl,
                subtitleUrl: subtitleUrl,
                tags: tags,
                cefrLevel: cefrLevel,
                score: score,
                isCategorized: isCategorized,
                lastSubtitleIndex: lastSubtitleIndex,
                lastPositionMs: lastPositionMs,
                durationMs: durationMs,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String videoUrl,
                required String subtitleUrl,
                Value<String?> tags = const Value.absent(),
                Value<String?> cefrLevel = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<bool> isCategorized = const Value.absent(),
                Value<int> lastSubtitleIndex = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MediasCompanion.insert(
                id: id,
                title: title,
                videoUrl: videoUrl,
                subtitleUrl: subtitleUrl,
                tags: tags,
                cefrLevel: cefrLevel,
                score: score,
                isCategorized: isCategorized,
                lastSubtitleIndex: lastSubtitleIndex,
                lastPositionMs: lastPositionMs,
                durationMs: durationMs,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MediasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediasTable,
      Media,
      $$MediasTableFilterComposer,
      $$MediasTableOrderingComposer,
      $$MediasTableAnnotationComposer,
      $$MediasTableCreateCompanionBuilder,
      $$MediasTableUpdateCompanionBuilder,
      (Media, BaseReferences<_$AppDatabase, $MediasTable, Media>),
      Media,
      PrefetchHooks Function()
    >;
typedef $$SubtitleTranslationsTableCreateCompanionBuilder =
    SubtitleTranslationsCompanion Function({
      Value<int> id,
      required int mediaId,
      required int subtitleIndex,
      required String originalText,
      Value<String?> translation,
      Value<String?> aiAnalysis,
      Value<DateTime> updatedAt,
    });
typedef $$SubtitleTranslationsTableUpdateCompanionBuilder =
    SubtitleTranslationsCompanion Function({
      Value<int> id,
      Value<int> mediaId,
      Value<int> subtitleIndex,
      Value<String> originalText,
      Value<String?> translation,
      Value<String?> aiAnalysis,
      Value<DateTime> updatedAt,
    });

class $$SubtitleTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $SubtitleTranslationsTable> {
  $$SubtitleTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtitleIndex => $composableBuilder(
    column: $table.subtitleIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalText => $composableBuilder(
    column: $table.originalText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiAnalysis => $composableBuilder(
    column: $table.aiAnalysis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubtitleTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubtitleTranslationsTable> {
  $$SubtitleTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtitleIndex => $composableBuilder(
    column: $table.subtitleIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalText => $composableBuilder(
    column: $table.originalText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiAnalysis => $composableBuilder(
    column: $table.aiAnalysis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubtitleTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubtitleTranslationsTable> {
  $$SubtitleTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get subtitleIndex => $composableBuilder(
    column: $table.subtitleIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalText => $composableBuilder(
    column: $table.originalText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiAnalysis => $composableBuilder(
    column: $table.aiAnalysis,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SubtitleTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubtitleTranslationsTable,
          SubtitleTranslation,
          $$SubtitleTranslationsTableFilterComposer,
          $$SubtitleTranslationsTableOrderingComposer,
          $$SubtitleTranslationsTableAnnotationComposer,
          $$SubtitleTranslationsTableCreateCompanionBuilder,
          $$SubtitleTranslationsTableUpdateCompanionBuilder,
          (
            SubtitleTranslation,
            BaseReferences<
              _$AppDatabase,
              $SubtitleTranslationsTable,
              SubtitleTranslation
            >,
          ),
          SubtitleTranslation,
          PrefetchHooks Function()
        > {
  $$SubtitleTranslationsTableTableManager(
    _$AppDatabase db,
    $SubtitleTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubtitleTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubtitleTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SubtitleTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> mediaId = const Value.absent(),
                Value<int> subtitleIndex = const Value.absent(),
                Value<String> originalText = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> aiAnalysis = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SubtitleTranslationsCompanion(
                id: id,
                mediaId: mediaId,
                subtitleIndex: subtitleIndex,
                originalText: originalText,
                translation: translation,
                aiAnalysis: aiAnalysis,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int mediaId,
                required int subtitleIndex,
                required String originalText,
                Value<String?> translation = const Value.absent(),
                Value<String?> aiAnalysis = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SubtitleTranslationsCompanion.insert(
                id: id,
                mediaId: mediaId,
                subtitleIndex: subtitleIndex,
                originalText: originalText,
                translation: translation,
                aiAnalysis: aiAnalysis,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubtitleTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubtitleTranslationsTable,
      SubtitleTranslation,
      $$SubtitleTranslationsTableFilterComposer,
      $$SubtitleTranslationsTableOrderingComposer,
      $$SubtitleTranslationsTableAnnotationComposer,
      $$SubtitleTranslationsTableCreateCompanionBuilder,
      $$SubtitleTranslationsTableUpdateCompanionBuilder,
      (
        SubtitleTranslation,
        BaseReferences<
          _$AppDatabase,
          $SubtitleTranslationsTable,
          SubtitleTranslation
        >,
      ),
      SubtitleTranslation,
      PrefetchHooks Function()
    >;
typedef $$TranslationPracticesTableCreateCompanionBuilder =
    TranslationPracticesCompanion Function({
      Value<int> id,
      required String originalText,
      Value<String?> questionText,
      required String userAnswer,
      required String translationMode,
      Value<int?> mediaId,
      Value<int?> subtitleIndex,
      Value<int?> score,
      Value<String?> tags,
      Value<DateTime> createdAt,
    });
typedef $$TranslationPracticesTableUpdateCompanionBuilder =
    TranslationPracticesCompanion Function({
      Value<int> id,
      Value<String> originalText,
      Value<String?> questionText,
      Value<String> userAnswer,
      Value<String> translationMode,
      Value<int?> mediaId,
      Value<int?> subtitleIndex,
      Value<int?> score,
      Value<String?> tags,
      Value<DateTime> createdAt,
    });

class $$TranslationPracticesTableFilterComposer
    extends Composer<_$AppDatabase, $TranslationPracticesTable> {
  $$TranslationPracticesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalText => $composableBuilder(
    column: $table.originalText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionText => $composableBuilder(
    column: $table.questionText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationMode => $composableBuilder(
    column: $table.translationMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtitleIndex => $composableBuilder(
    column: $table.subtitleIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationPracticesTableOrderingComposer
    extends Composer<_$AppDatabase, $TranslationPracticesTable> {
  $$TranslationPracticesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalText => $composableBuilder(
    column: $table.originalText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionText => $composableBuilder(
    column: $table.questionText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationMode => $composableBuilder(
    column: $table.translationMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtitleIndex => $composableBuilder(
    column: $table.subtitleIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationPracticesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranslationPracticesTable> {
  $$TranslationPracticesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get originalText => $composableBuilder(
    column: $table.originalText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionText => $composableBuilder(
    column: $table.questionText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translationMode => $composableBuilder(
    column: $table.translationMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get subtitleIndex => $composableBuilder(
    column: $table.subtitleIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TranslationPracticesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranslationPracticesTable,
          TranslationPractice,
          $$TranslationPracticesTableFilterComposer,
          $$TranslationPracticesTableOrderingComposer,
          $$TranslationPracticesTableAnnotationComposer,
          $$TranslationPracticesTableCreateCompanionBuilder,
          $$TranslationPracticesTableUpdateCompanionBuilder,
          (
            TranslationPractice,
            BaseReferences<
              _$AppDatabase,
              $TranslationPracticesTable,
              TranslationPractice
            >,
          ),
          TranslationPractice,
          PrefetchHooks Function()
        > {
  $$TranslationPracticesTableTableManager(
    _$AppDatabase db,
    $TranslationPracticesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationPracticesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationPracticesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TranslationPracticesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> originalText = const Value.absent(),
                Value<String?> questionText = const Value.absent(),
                Value<String> userAnswer = const Value.absent(),
                Value<String> translationMode = const Value.absent(),
                Value<int?> mediaId = const Value.absent(),
                Value<int?> subtitleIndex = const Value.absent(),
                Value<int?> score = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TranslationPracticesCompanion(
                id: id,
                originalText: originalText,
                questionText: questionText,
                userAnswer: userAnswer,
                translationMode: translationMode,
                mediaId: mediaId,
                subtitleIndex: subtitleIndex,
                score: score,
                tags: tags,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String originalText,
                Value<String?> questionText = const Value.absent(),
                required String userAnswer,
                required String translationMode,
                Value<int?> mediaId = const Value.absent(),
                Value<int?> subtitleIndex = const Value.absent(),
                Value<int?> score = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TranslationPracticesCompanion.insert(
                id: id,
                originalText: originalText,
                questionText: questionText,
                userAnswer: userAnswer,
                translationMode: translationMode,
                mediaId: mediaId,
                subtitleIndex: subtitleIndex,
                score: score,
                tags: tags,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationPracticesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranslationPracticesTable,
      TranslationPractice,
      $$TranslationPracticesTableFilterComposer,
      $$TranslationPracticesTableOrderingComposer,
      $$TranslationPracticesTableAnnotationComposer,
      $$TranslationPracticesTableCreateCompanionBuilder,
      $$TranslationPracticesTableUpdateCompanionBuilder,
      (
        TranslationPractice,
        BaseReferences<
          _$AppDatabase,
          $TranslationPracticesTable,
          TranslationPractice
        >,
      ),
      TranslationPractice,
      PrefetchHooks Function()
    >;
typedef $$TranslationChatsTableCreateCompanionBuilder =
    TranslationChatsCompanion Function({
      Value<int> id,
      required int practiceId,
      required String role,
      required String content,
      Value<DateTime> createdAt,
    });
typedef $$TranslationChatsTableUpdateCompanionBuilder =
    TranslationChatsCompanion Function({
      Value<int> id,
      Value<int> practiceId,
      Value<String> role,
      Value<String> content,
      Value<DateTime> createdAt,
    });

class $$TranslationChatsTableFilterComposer
    extends Composer<_$AppDatabase, $TranslationChatsTable> {
  $$TranslationChatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get practiceId => $composableBuilder(
    column: $table.practiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationChatsTableOrderingComposer
    extends Composer<_$AppDatabase, $TranslationChatsTable> {
  $$TranslationChatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get practiceId => $composableBuilder(
    column: $table.practiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationChatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranslationChatsTable> {
  $$TranslationChatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get practiceId => $composableBuilder(
    column: $table.practiceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TranslationChatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranslationChatsTable,
          TranslationChat,
          $$TranslationChatsTableFilterComposer,
          $$TranslationChatsTableOrderingComposer,
          $$TranslationChatsTableAnnotationComposer,
          $$TranslationChatsTableCreateCompanionBuilder,
          $$TranslationChatsTableUpdateCompanionBuilder,
          (
            TranslationChat,
            BaseReferences<
              _$AppDatabase,
              $TranslationChatsTable,
              TranslationChat
            >,
          ),
          TranslationChat,
          PrefetchHooks Function()
        > {
  $$TranslationChatsTableTableManager(
    _$AppDatabase db,
    $TranslationChatsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationChatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationChatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationChatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> practiceId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TranslationChatsCompanion(
                id: id,
                practiceId: practiceId,
                role: role,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int practiceId,
                required String role,
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
              }) => TranslationChatsCompanion.insert(
                id: id,
                practiceId: practiceId,
                role: role,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationChatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranslationChatsTable,
      TranslationChat,
      $$TranslationChatsTableFilterComposer,
      $$TranslationChatsTableOrderingComposer,
      $$TranslationChatsTableAnnotationComposer,
      $$TranslationChatsTableCreateCompanionBuilder,
      $$TranslationChatsTableUpdateCompanionBuilder,
      (
        TranslationChat,
        BaseReferences<_$AppDatabase, $TranslationChatsTable, TranslationChat>,
      ),
      TranslationChat,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<String> type,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<String> type,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                type: type,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<String> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                type: type,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VocabulariesTableTableManager get vocabularies =>
      $$VocabulariesTableTableManager(_db, _db.vocabularies);
  $$MediasTableTableManager get medias =>
      $$MediasTableTableManager(_db, _db.medias);
  $$SubtitleTranslationsTableTableManager get subtitleTranslations =>
      $$SubtitleTranslationsTableTableManager(_db, _db.subtitleTranslations);
  $$TranslationPracticesTableTableManager get translationPractices =>
      $$TranslationPracticesTableTableManager(_db, _db.translationPractices);
  $$TranslationChatsTableTableManager get translationChats =>
      $$TranslationChatsTableTableManager(_db, _db.translationChats);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
