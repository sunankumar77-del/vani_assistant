import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AIService {
  static const _storage = FlutterSecureStorage();

  static Future<String> askVani({
    required String prompt,
    required String assistantName,
    required String personality,
  }) async {
    final geminiKey = await _storage.read(key: "gemini_key");
    if (geminiKey == null || geminiKey.isEmpty) {
      return "Pehle Settings > Connections me jaakar apni Gemini API key add karo.";
    }

    final systemPrompt =
        "You are $assistantName, a helpful voice-first AI assistant. Respond in $personality personality mode. Support Hindi, Hinglish, and English naturally.";

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$geminiKey",
    );

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": "$systemPrompt\n\nUser: $prompt"}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["candidates"][0]["content"]["parts"][0]["text"] ?? "No response.";
    } else {
      return "API Error (${response.statusCode}): Key ya internet check karein.";
    }
  }
}
