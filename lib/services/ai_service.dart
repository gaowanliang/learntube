import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AIResponseChunk {
  final String? content;
  final String? reasoningContent;

  AIResponseChunk({this.content, this.reasoningContent});
}

class AIService {
  static const String _kApiKeyPrefsKey =
      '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';
  static const String _kModelPrefsKey = 'ai_model_name';
  static const String _kBaseUrl =
      'https://integrate.api.nvidia.com/v1/chat/completions';
  
  static const List<String> supportedModels = [
    "moonshotai/kimi-k2.5",
    'deepseek-ai/deepseek-v3.2',
    'deepseek-ai/deepseek-v3.1-terminus',
    'deepseek-ai/deepseek-v3.1',
    'z-ai/glm4.7',
  ];

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kApiKeyPrefsKey, key);
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kApiKeyPrefsKey);
  }

  Future<void> setModel(String model) async {
    if (!supportedModels.contains(model)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kModelPrefsKey, model);
  }

  Future<String> getModel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kModelPrefsKey) ?? supportedModels.first;
  }

  Stream<AIResponseChunk> translateToChineseStream(String text) async* {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API Key not found. Please set it in Settings.');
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
          "role": "user",
          "content": "Translate the following text to Chinese:\n$text",
        },
      ],
      "temperature": 1,
      "top_p": 0.95,
      "max_tokens": 8192,
      "stream": true,
      "extra_body": {
        "chat_template_kwargs": {"thinking": true},
      }, // Per user script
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

            if (content != null || reasoning != null) {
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
    } finally {
      client.close();
    }
  }

  Stream<AIResponseChunk> streamChat(String userMessage, {String? systemMessage}) async* {
    final messages = <Map<String, String>>[];
    if (systemMessage != null) {
      messages.add({'role': 'system', 'content': systemMessage});
    }
    messages.add({'role': 'user', 'content': userMessage});
    yield* streamChatWithHistory(messages);
  }

  Stream<AIResponseChunk> streamChatWithHistory(List<Map<String, String>> messages) async* {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API Key not found. Please set it in Settings.');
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
      "messages": messages,
      "temperature": 0.7,
      "top_p": 0.95,
      "max_tokens": 4096,
      "stream": true,
      "extra_body": {
        "chat_template_kwargs": {"thinking": true},
      },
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

            if (content != null || reasoning != null) {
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
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> analyzeContent(String text) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API Key not found. Please set it in Settings.');
    }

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
          "content": "You are an expert linguistic analyzer. Respond ONLY with valid JSON."
        },
        {
          "role": "user",
          "content": '''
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
'''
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
      return {
        'data': parsed,
        'raw': content,
      };
    }
    
    throw Exception('Failed to parse JSON from AI response: $content');
  }

  // Generate a cloze (fill-in-the-blank) version of the sentence
  Stream<String> generateClozeStream(String text) async* {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) yield text; // Fallback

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
          "role": "user",
          "content": '''
You are a language learning assistant.
Create a "Cloze Test" (Fill-in-the-blank) from the following English sentence.
Rules:
1. Replace 30-50% of the key vocabulary words (verbs, nouns, adjectives) with "____" (4 underscores).
2. If the sentence is short (less than 6 words), replace at least 2 words if possible.
3. Keep easy grammar words (the, a, is, of, to, in, on) visible to provide context, unless necessary to make it challenging.
4. Output ONLY the modified sentence with blanks. Do not provide answers or explanations.

Sentence: "$text"
''',
        },
      ],
      "temperature": 0.7, // Higher temp for variability
      "stream": true,
    });

    final request = http.Request('POST', url);
    request.headers.addAll(headers);
    request.body = body;

    final client = http.Client();
    try {
      final response = await client.send(request);
      if (response.statusCode != 200) throw Exception('API Error');

      await for (final chunk in response.stream.transform(utf8.decoder).transform(const LineSplitter())) {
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

  // Evaluate user's incorrect dictation
  Stream<String> evaluateDictationStream(String original, String user) async* {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) yield "无法连接 AI";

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
          "content": "You are a helpful English teacher for Chinese students."
        },
        {
          "role": "user",
          "content": '''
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

      await for (final chunk in response.stream.transform(utf8.decoder).transform(const LineSplitter())) {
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

  Future<String> sendMessage(String message) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API Key not found');
    }

    final currentModel = await getModel();
    final url = Uri.parse(_kBaseUrl);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    final body = jsonEncode({
      "model": currentModel,
      "messages": [
        {"role": "user", "content": message}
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
