import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart';
import '../core/database/app_database.dart';

class AIResponseChunk {
  final String? content;
  final String? reasoningContent;

  AIResponseChunk({this.content, this.reasoningContent});
}

class AiUnavailableException implements Exception {
  final String message;
  const AiUnavailableException(this.message);

  @override
  String toString() => message;
}

class InterpretationEvaluation {
  final int score;
  final String verdict;
  final String feedback;
  final String referenceChinese;
  final String referenceEnglish;

  const InterpretationEvaluation({
    required this.score,
    required this.verdict,
    required this.feedback,
    required this.referenceChinese,
    required this.referenceEnglish,
  });
}

enum ThinkingCapability {
  none, // Does not support thinking
  optional, // Supports thinking (can be enabled/disabled)
  native, // Always thinks (native thinking model)
}

class AIModel {
  final String id;
  final String company;
  final String name;
  final ThinkingCapability thinkingCapability;

  const AIModel({
    required this.id,
    required this.company,
    required this.name,
    this.thinkingCapability = ThinkingCapability.none,
  });

  // Helper for backward compatibility or simple checks
  bool get isThinking => thinkingCapability != ThinkingCapability.none;
}

class AIService {
  static final AIService _instance = AIService._privateConstructor();
  factory AIService() => _instance;
  AIService._privateConstructor();

  final AppDatabase _db = AppDatabase();

  static const String _kApiKeyPrefsKey = 'ai_api_key';
  static const String _kAiUnavailableMessage = 'AI 功能不可用，请先在设置中填写 API Key。';
  static const String _kModelPrefsKey = 'ai_model_name';
  static const String _kEnableThinkingPrefsKey =
      'ai_enable_thinking'; // New key
  static const String _kBaseUrl =
      'https://integrate.api.nvidia.com/v1/chat/completions';

  static const List<AIModel> allModels = [
    AIModel(
      id: "qwen/qwen3.5-397b-a17b",
      company: "Qwen",
      name: "Qwen 3.5-397B a17b",
      thinkingCapability: ThinkingCapability.optional,
    ),
    AIModel(
      id: "moonshotai/kimi-k2.5",
      company: "Moonshot AI",
      name: "Kimi k2.5",
      thinkingCapability: ThinkingCapability.optional,
    ),
    AIModel(
      id: "moonshotai/kimi-k2-thinking",
      company: "Moonshot AI",
      name: "Kimi k2 Thinking",
      thinkingCapability: ThinkingCapability.native,
    ),
    AIModel(
      id: 'deepseek-ai/deepseek-v3.2',
      company: "DeepSeek",
      name: "DeepSeek V3.2",
      thinkingCapability: ThinkingCapability.optional,
    ),
    AIModel(
      id: 'deepseek-ai/deepseek-v3.1-terminus',
      company: "DeepSeek",
      name: "DeepSeek V3.1 Terminus",
      thinkingCapability: ThinkingCapability.optional,
    ),
    AIModel(
      id: 'deepseek-ai/deepseek-v3.1',
      company: "DeepSeek",
      name: "DeepSeek V3.1",
      thinkingCapability: ThinkingCapability.optional,
    ),
    AIModel(
      id: 'z-ai/glm4.7',
      company: "Zhipu AI",
      name: "GLM 4.7",
      thinkingCapability: ThinkingCapability.optional,
    ),
    AIModel(
      id: 'openai/gpt-oss-120b',
      company: "OpenAI",
      name: "GPT-OSS 120B",
      thinkingCapability: ThinkingCapability.optional,
    ),
  ];

  static List<String> get supportedModels =>
      allModels.map((e) => e.id).toList();

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kApiKeyPrefsKey, key.trim());
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString(_kApiKeyPrefsKey)?.trim();
    if (key == null || key.isEmpty) return null;
    return key;
  }

  String _requireApiKey(String? apiKey) {
    final normalized = apiKey?.trim();
    if (normalized == null || normalized.isEmpty) {
      throw const AiUnavailableException(_kAiUnavailableMessage);
    }
    return normalized;
  }

  Future<Map<String, dynamic>> _getAiConfig() async {
    final record = await (_db.select(
      _db.appSettings,
    )..where((t) => t.key.equals('ai_config'))).getSingleOrNull();
    if (record != null && record.value.isNotEmpty) {
      try {
        return jsonDecode(record.value) as Map<String, dynamic>;
      } catch (e) {
        print('Error parsing ai_config: $e');
      }
    }
    return {};
  }

  Future<void> _saveAiConfig(Map<String, dynamic> config) async {
    final jsonStr = jsonEncode(config);
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: 'ai_config',
            value: jsonStr,
            type: const Value('json'),
          ),
        );
  }

  Future<void> setModel(String model) async {
    if (!supportedModels.contains(model)) return;
    final config = await _getAiConfig();
    config['model'] = model;
    await _saveAiConfig(config);
  }

  Future<String> getModel() async {
    final config = await _getAiConfig();
    return config['model'] as String? ?? supportedModels.first;
  }

  Future<void> setThinkingEnabled(bool enabled) async {
    final config = await _getAiConfig();
    config['thinking_enabled'] = enabled;
    await _saveAiConfig(config);
  }

  Future<bool> isThinkingEnabled() async {
    final config = await _getAiConfig();
    return config['thinking_enabled'] as bool? ?? true;
  }

  Future<AIModel> getCurrentModelInfo() async {
    final modelId = await getModel();
    try {
      return allModels.firstWhere((m) => m.id == modelId);
    } catch (_) {
      // Fallback if ID not found in predefined list
      return AIModel(
        id: modelId,
        company: 'Unknown',
        name: modelId,
        thinkingCapability: ThinkingCapability.none,
      );
    }
  }

  Stream<AIResponseChunk> translateToChineseStream(String text) async* {
    final apiKey = _requireApiKey(await getApiKey());

    final currentModelEnum = await getCurrentModelInfo();
    final thinkingEnabled = await isThinkingEnabled();

    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
      'Accept': 'text/event-stream',
    };

    final Map<String, dynamic> extraBody = {};
    // Only add thinking param if model supports it and user wants it
    if (currentModelEnum.thinkingCapability == ThinkingCapability.optional &&
        thinkingEnabled) {
      extraBody["chat_template_kwargs"] = {"thinking": true};
    } else if (currentModelEnum.thinkingCapability ==
        ThinkingCapability.native) {
      // Native models might default to thinking, or require no param.
      // Usually native thinking models like o1 don't need params,
      // but some API gateways might still respect the flag or ignore it.
      // Let's pass it if 'enable' is conceptually true, or just leave it to default.
      // User requirement: "Only for thinking models, if selected (to disable), it takes effect"
      // If native, usually you CANNOT disable it.
      // If optional, you CAN.
      // So logic: If optional & enabled -> send true.
      // If native -> usually always thinks.
    }

    final body = jsonEncode({
      "model": currentModelEnum.id,
      "messages": [
        {
          "role": "user",
          "content": "Translate the following text to Chinese:\n$text",
        },
      ],
      "temperature": 1,
      "top_p": 0.95,
      "max_tokens": 8192,
      "stream": true,
      if (extraBody.isNotEmpty) "extra_body": extraBody,
    });

    final request = http.Request('POST', url);
    request.headers.addAll(headers);
    request.body = body;

    final client = http.Client();
    try {
      final response = await client.send(request);

      if (response.statusCode != 200) {
        final errorBody = await response.stream.bytesToString();
        throw Exception('API Error: ${response.statusCode} $errorBody');
      }

      bool thinkingStarted = false;
      bool thinkingEnded = false;

      await for (final chunk
          in response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (chunk.trim().isEmpty) continue;
        if (!chunk.startsWith('data: ')) continue;

        final dataStr = chunk.substring(6).trim();
        if (dataStr == '[DONE]') break;

        try {
          final data = jsonDecode(dataStr);
          final choices = data['choices'] as List;
          if (choices.isNotEmpty) {
            final delta = choices[0]['delta'];
            final content = delta['content'] as String?;
            final reasoning = delta['reasoning_content'] as String?;

            if (reasoning != null && reasoning.isNotEmpty) {
              String payload = reasoning;
              if (!thinkingStarted) {
                payload = '<think>$payload';
                thinkingStarted = true;
              }
              yield AIResponseChunk(
                content: payload,
                reasoningContent: reasoning,
              );
            }

            if (content != null && content.isNotEmpty) {
              if (thinkingStarted && !thinkingEnded) {
                yield AIResponseChunk(content: '</think>');
                thinkingEnded = true;
              }
              yield AIResponseChunk(
                content: content,
                reasoningContent: reasoning,
              );
            }
          }
        } catch (e) {
          // Ignore parse errors for partial chunks
          print('Parse error: $e');
        }
      }

      if (thinkingStarted && !thinkingEnded) {
        yield AIResponseChunk(content: '</think>');
      }
    } finally {
      client.close();
    }
  }

  Stream<AIResponseChunk> streamChat(
    String userMessage, {
    String? systemMessage,
  }) async* {
    final messages = <Map<String, String>>[];
    if (systemMessage != null) {
      messages.add({'role': 'system', 'content': systemMessage});
    }
    messages.add({'role': 'user', 'content': userMessage});
    yield* streamChatWithHistory(messages);
  }

  Stream<AIResponseChunk> streamChatWithHistory(
    List<Map<String, String>> messages,
  ) async* {
    final apiKey = _requireApiKey(await getApiKey());

    final currentModelEnum = await getCurrentModelInfo();
    final thinkingEnabled = await isThinkingEnabled();

    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
      'Accept': 'text/event-stream',
    };

    final Map<String, dynamic> extraBody = {};
    if (currentModelEnum.thinkingCapability == ThinkingCapability.optional &&
        thinkingEnabled) {
      extraBody["chat_template_kwargs"] = {"thinking": true};
    }

    final body = jsonEncode({
      "model": currentModelEnum.id,
      "messages": messages,
      "temperature": 0.7,
      "top_p": 0.95,
      "max_tokens": 4096,
      "stream": true,
      if (extraBody.isNotEmpty) "extra_body": extraBody,
    });

    final request = http.Request('POST', url);
    request.headers.addAll(headers);
    request.body = body;

    final client = http.Client();
    try {
      final response = await client.send(request);

      if (response.statusCode != 200) {
        final errorBody = await response.stream.bytesToString();
        throw Exception('API Error: ${response.statusCode} $errorBody');
      }

      bool thinkingStarted = false;
      bool thinkingEnded = false;

      await for (final chunk
          in response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (chunk.trim().isEmpty) continue;
        if (!chunk.startsWith('data: ')) continue;

        final dataStr = chunk.substring(6).trim();
        if (dataStr == '[DONE]') break;

        try {
          final data = jsonDecode(dataStr);
          final choices = data['choices'] as List;
          if (choices.isNotEmpty) {
            final delta = choices[0]['delta'];
            final content = delta['content'] as String?;
            final reasoning = delta['reasoning_content'] as String?;

            if (reasoning != null && reasoning.isNotEmpty) {
              String payload = reasoning;
              if (!thinkingStarted) {
                payload = '<think>$payload';
                thinkingStarted = true;
              }
              yield AIResponseChunk(
                content: payload,
                reasoningContent: reasoning,
              );
            }

            if (content != null && content.isNotEmpty) {
              if (thinkingStarted && !thinkingEnded) {
                yield AIResponseChunk(content: '</think>');
                thinkingEnded = true;
              }
              yield AIResponseChunk(
                content: content,
                reasoningContent: reasoning,
              );
            }
          }
        } catch (e) {
          print('Parse error: $e');
        }
      }

      if (thinkingStarted && !thinkingEnded) {
        yield AIResponseChunk(content: '</think>');
      }
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> analyzeContent(String text) async {
    final apiKey = _requireApiKey(await getApiKey());

    final currentModel = await getModel();
    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    // Truncate text if too long to save tokens, keep first 4000 chars which is usually enough for classification
    final truncatedText = text.length > 4000 ? text.substring(0, 4000) : text;

    final body = jsonEncode({
      "model": currentModel,
      "messages": [
        {
          "role": "system",
          "content":
              "You are an expert linguistic analyzer. Respond ONLY with valid JSON.",
        },
        {
          "role": "user",
          "content":
              '''
Analyze the following English text (video subtitles) and provide:
1. A concise and engaging Title (summary of the content).
2. Tags (max 3, e.g., 'Daily Life', 'Technology', 'Science').
3. CEFR Level (A1, A2, B1, B2, C1, C2).
4. Difficulty Score (0.0 to 10.0).

Return JSON format:
{
  "title": "The Generated Title",
  "tags": ["Tag1", "Tag2"],
  "cefr": "B1",
  "score": 6.5
}

Text:
$truncatedText
''',
        },
      ],
      "temperature": 0.3, // Lower temperature for deterministic JSON
      "max_tokens": 1000,
      "stream": false,
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode != 200) {
      throw Exception('API Error: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final content = data['choices'][0]['message']['content'] as String;

    // Clean up content to find JSON
    final jsonStart = content.indexOf('{');
    final jsonEnd = content.lastIndexOf('}');

    if (jsonStart != -1 && jsonEnd != -1) {
      final jsonStr = content.substring(jsonStart, jsonEnd + 1);
      final parsed = jsonDecode(jsonStr);
      return {'data': parsed, 'raw': content};
    }

    throw Exception('Failed to parse JSON from AI response: $content');
  }

  // Generate a cloze (fill-in-the-blank) version of the sentence
  Stream<String> generateClozeStream(String text) async* {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      yield text; // Fallback when AI is unavailable
      return;
    }

    final currentModelEnum = await getCurrentModelInfo();
    final thinkingEnabled = await isThinkingEnabled();
    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
      'Accept': 'text/event-stream',
    };

    final Map<String, dynamic> extraBody = {};
    if (currentModelEnum.thinkingCapability == ThinkingCapability.optional &&
        thinkingEnabled) {
      extraBody["chat_template_kwargs"] = {"thinking": true};
    }

    final body = jsonEncode({
      "model": currentModelEnum.id,
      "messages": [
        {
          "role": "user",
          "content":
              '''
You are a language learning assistant.
Create a "Cloze Test" (Fill-in-the-blank) from the following English sentence.
Rules:
1. Replace as many core vocabulary words (verbs, nouns, adjectives, and phrases) as possible with “____” (four underscores).
2. If the sentence is short (less than 6 words), replace at least 2 words if possible.
3. Retain basic grammatical words (the, a, is, of, to, in, on) to provide context, unless you believe they require practice (i.e., they represent an important grammar point).
4. Output ONLY the modified sentence with blanks. Do not provide answers or explanations.

Sentence: "$text"
''',
        },
      ],
      "temperature": 0.5, // Reduced temp for more consistent output
      "stream": true,
      if (extraBody.isNotEmpty) "extra_body": extraBody,
    });

    final request = http.Request('POST', url);
    request.headers.addAll(headers);
    request.body = body;

    final client = http.Client();
    try {
      final response = await client.send(request);
      if (response.statusCode != 200) throw Exception('API Error');

      bool thinkingStarted = false;
      bool thinkingEnded = false;

      await for (final chunk
          in response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (chunk.trim().isEmpty || !chunk.startsWith('data: ')) continue;
        final dataStr = chunk.substring(6).trim();
        if (dataStr == '[DONE]') break;
        try {
          final data = jsonDecode(dataStr);
          final choices = data['choices'] as List;
          if (choices.isNotEmpty) {
            final delta = choices[0]['delta'];
            final content = delta['content'] as String?;
            final reasoning = delta['reasoning_content'] as String?;

            if (reasoning != null && reasoning.isNotEmpty) {
              String payload = reasoning;
              if (!thinkingStarted) {
                payload = '<think>$payload';
                thinkingStarted = true;
              }
              yield payload;
            }

            if (content != null && content.isNotEmpty) {
              if (thinkingStarted && !thinkingEnded) {
                yield '</think>';
                thinkingEnded = true;
              }
              yield content;
            }
          }
        } catch (_) {}
      }

      if (thinkingStarted && !thinkingEnded) {
        yield '</think>';
      }
    } finally {
      client.close();
    }
  }

  // Evaluate user's incorrect dictation
  Stream<String> evaluateDictationStream(String original, String user) async* {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      yield _kAiUnavailableMessage;
      return;
    }

    final currentModel = await getModel();
    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
      'Accept': 'text/event-stream',
    };

    final body = jsonEncode({
      "model": currentModel,
      "messages": [
        {
          "role": "system",
          "content": "You are a helpful English teacher for Chinese students.",
        },
        {
          "role": "user",
          "content":
              '''
Evaluate the student's dictation.
Original Sentence: "$original"
Student Input: "$user"

Please provide a concise analysis in CHINESE (max 50 words):
1. If the meaning is correct (synonyms used), praise them but point out the original word.
2. If there are spelling/grammar errors, explain them.
3. If completely wrong, provide a hint.
''',
        },
      ],
      "temperature": 0.7,
      "stream": true,
    });

    final request = http.Request('POST', url);
    request.headers.addAll(headers);
    request.body = body;

    final client = http.Client();
    try {
      final response = await client.send(request);
      if (response.statusCode != 200) throw Exception('API Error');

      await for (final chunk
          in response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (chunk.trim().isEmpty || !chunk.startsWith('data: ')) continue;
        final dataStr = chunk.substring(6).trim();
        if (dataStr == '[DONE]') break;
        try {
          final data = jsonDecode(dataStr);
          final content = data['choices'][0]['delta']['content'] as String?;
          if (content != null) yield content;
        } catch (_) {}
      }
    } finally {
      client.close();
    }
  }

  Future<InterpretationEvaluation> evaluateInterpretation({
    required String originalSentence,
    required String learnerAnswer,
  }) async {
    final apiKey = _requireApiKey(await getApiKey());

    final currentModelEnum = await getCurrentModelInfo();
    final thinkingEnabled = await isThinkingEnabled();

    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    final Map<String, dynamic> extraBody = {};
    if (currentModelEnum.thinkingCapability == ThinkingCapability.optional &&
        thinkingEnabled) {
      extraBody["chat_template_kwargs"] = {"thinking": true};
    }

    final body = jsonEncode({
      "model": currentModelEnum.id,
      "messages": [
        {
          "role": "system",
          "content":
              "You are a strict but supportive English learning evaluator for Chinese learners. "
              "Always return valid JSON only.",
        },
        {
          "role": "user",
          "content":
              '''
Student listened to an English subtitle once and then explained the meaning.

Original English subtitle:
"$originalSentence"

Student explanation (Chinese or English):
"$learnerAnswer"

Evaluate semantic correctness (not exact wording). A Chinese or English answer is acceptable.
Return JSON only with this schema:
{
  "score": 0-100 integer,
  "verdict": "一句话结论（中文）",
  "feedback": "最多60字中文点评，说明主要优点/问题",
  "reference_chinese": "原句自然中文释义",
  "reference_english": "原句英文释义（可与原句同义改写）"
}
''',
        },
      ],
      "temperature": 0.2,
      "max_tokens": 1200,
      "stream": false,
      if (extraBody.isNotEmpty) "extra_body": extraBody,
    });

    final response = await http.post(url, headers: headers, body: body);
    if (response.statusCode != 200) {
      throw Exception('API Error: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final content = data['choices'][0]['message']['content'] as String;
    final parsed =
        jsonDecode(_extractJsonBlock(content)) as Map<String, dynamic>;

    final rawScore = parsed['score'];
    int score;
    if (rawScore is num) {
      score = rawScore.round();
    } else {
      score = int.tryParse(rawScore?.toString() ?? '') ?? 0;
    }
    score = score.clamp(0, 100).toInt();

    return InterpretationEvaluation(
      score: score,
      verdict: (parsed['verdict'] ?? '').toString().trim(),
      feedback: (parsed['feedback'] ?? '').toString().trim(),
      referenceChinese: (parsed['reference_chinese'] ?? '').toString().trim(),
      referenceEnglish: (parsed['reference_english'] ?? '').toString().trim(),
    );
  }

  String _extractJsonBlock(String responseText) {
    final cleaned = responseText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
    final jsonStart = cleaned.indexOf('{');
    final jsonEnd = cleaned.lastIndexOf('}');
    if (jsonStart == -1 || jsonEnd == -1 || jsonEnd <= jsonStart) {
      throw Exception('Failed to parse JSON from AI response: $responseText');
    }
    return cleaned.substring(jsonStart, jsonEnd + 1);
  }

  Future<String> sendMessage(String message) async {
    final apiKey = _requireApiKey(await getApiKey());

    final currentModel = await getModel();
    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    final body = jsonEncode({
      "model": currentModel,
      "messages": [
        {"role": "user", "content": message},
      ],
      "temperature": 0.7,
      "stream": false,
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode != 200) {
      throw Exception('API Error: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final content = data['choices'][0]['message']['content'] as String;
    return content;
  }
}
