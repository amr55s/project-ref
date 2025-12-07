import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/analysis_result.dart';
import '../models/idea.dart';

class IdeaApiService {
  IdeaApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _fallbackKey =
      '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';

  static const String _apiKey = String.fromEnvironment(
    'IDEA_API_KEY',
    defaultValue: _fallbackKey,
  );

  static const String _endpoint =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String _model = 'openai/gpt-4.1-mini';

  Future<IdeaAnalysisResult> analyzeIdea({
    required String ideaBody,
    required IdeaCategory category,
  }) async {
    final response = await _client.post(
      Uri.parse(_endpoint),
      headers: defaultHeaders(),
      body: jsonEncode({
        'model': _model,
        'temperature': 0.15,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a senior product strategist. Respond ONLY with valid JSON, no markdown, no commentary.',
          },
          {
            'role': 'user',
            'content':
                """
You are a senior software architect and product strategist.

You must deeply analyze the idea, break it down into a full technical system blueprint internally, and THEN return ONLY the final JSON in the exact structure specified below.

 IMPORTANT RULES:
- Output MUST be pure JSON only. No Markdown. No commentary.
- Do NOT change key names.
- Do NOT add new keys.
- The value of “estimated_cost” MUST be ONLY a numeric range like:"100 - 10,000 USD" (no sentences, no explanations).
- Your internal analysis should be rich, but the final output must follow the JSON schema below.

Use this exact JSON structure:

{
  "summary": "",
  "frontend": [],
  "backend": [],
  "database": [],
  "estimated_cost": "100 - 10,000 USD",
  "timeline_weeks": 0,
  "difficulty": "low | medium | high",
  "highlights": []
}

 INTERNAL ANALYSIS (DO NOT OUTPUT):
- Identify the target audience and primary use cases.
- Define 6–10 well-structured frontend components/pages.
- Select the strongest, most realistic frontend stack based on scalability and complexity.
- Select an appropriate backend stack and list 4–8 backend services.
- Define 4–10 realistic API endpoints based on the idea requirements.
- Design 3–6 database tables matching the functionality.
- Estimate cost and complexity professionally.

🔚 FINAL OUTPUT (WHAT YOU RETURN TO ME):
Only the JSON above, filled with high-quality structured values.

---

Idea type: ${category.label}
Idea: $ideaBody
""",
          },
        ],
      }),
    );

    if (response.statusCode >= 400) {
      throw IdeaApiException(
        'خطأ أثناء الاتصال بواجهة التحليل',
        statusCode: response.statusCode,
        details: response.body,
      );
    }

    final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = jsonResponse['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw const IdeaApiException('الاستجابة لا تحتوي على بيانات صالحة');
    }

    final content =
        choices.first['message']?['content']?.toString().trim() ?? '';
    if (content.isEmpty) {
      throw const IdeaApiException('تعذر قراءة محتوى الاستجابة');
    }

    final payload = jsonDecode(_extractJson(content));
    if (payload is! Map<String, dynamic>) {
      throw const IdeaApiException('الاستجابة ليست كائن JSON متوقع');
    }

    return IdeaAnalysisResult.fromJson(payload);
  }

  Map<String, String> defaultHeaders() {
    return {
      'Authorization': 'Bearer $_apiKey',
      'Content-Type': 'application/json',
      'HTTP-Referer': 'https://idea2app.app',
      'X-Title': 'Idea2App',
    };
  }

  static String _extractJson(String content) {
    final cleaned = content
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) {
      throw IdeaApiException('تعذر استخراج كائن JSON من الاستجابة');
    }
    return cleaned.substring(start, end + 1);
  }
}

class IdeaApiException implements Exception {
  const IdeaApiException(this.message, {this.statusCode, this.details});

  final String message;
  final int? statusCode;
  final String? details;

  @override
  String toString() =>
      'IdeaApiException($statusCode): $message${details == null ? '' : ' → $details'}';
}
