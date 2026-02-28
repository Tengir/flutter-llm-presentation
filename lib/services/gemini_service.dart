import 'dart:convert';
import 'package:http/http.dart' as http;
import 'chat_api_service.dart';

class GeminiService implements ChatApiService {
  final String apiKey;
  final String _baseUrl = "https://generativelanguage.googleapis.com/v1beta/models";
  final String modelName = "gemini-2.5-flash";
  GeminiService(this.apiKey);

  @override
  Future<String> sendMessage(List<Map<String, String>> history) async {
    final url = "$_baseUrl/$modelName:generateContent?key=$apiKey";

    try {
      final body = jsonEncode({
        "contents": history.map((m) => {
          "role": m['role'] == 'assistant' ? 'model' : 'user',
          "parts": [{"text": m['content']}]
        }).toList(),
        "generationConfig": {
          "temperature": 0.7,
          "maxOutputTokens": 2048,
        }
      });

      print("--- [DEBUG] Отправляем запрос к Gemini ---");
      print("Тело запроса: $body");

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print("--- [DEBUG] Статус код: ${response.statusCode} ---");

      if (response.statusCode == 200) {
        final String decodedBody = utf8.decode(response.bodyBytes);
        print("--- [DEBUG] Полный ответ от API: $decodedBody ---");

        final data = jsonDecode(decodedBody);
        final String resultText = data['candidates'][0]['content']['parts'][0]['text'];

        print("--- [DEBUG] Извлеченный текст: ${resultText.substring(0, resultText.length > 50 ? 50 : resultText.length)}...");

        return resultText;
      } else {
        print("--- [DEBUG] Ошибка API: ${response.body} ---");
        return "Ошибка API: ${response.statusCode}";
      }
    } catch (e) {
      print("--- [DEBUG] Критическая ошибка: $e ---");
      return "Сетевая ошибка: $e";
    }
  }
}