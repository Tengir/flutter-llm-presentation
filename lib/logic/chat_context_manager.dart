import '../models/chat_message.dart';

class ChatContextManager {
  final List<ChatMessage> _messages = [];
  final int maxHistory = 10; // Храним только 10 последних сообщений

  void addMessage(ChatMessage msg) {
    _messages.add(msg);
    if (_messages.length > maxHistory) {
      _messages.removeAt(0); // Удаляем самое старое
    }
  }

  // Превращаем наши объекты в формат, который понимает LLM
  List<Map<String, String>> prepareHistoryForApi() {
    List<Map<String, String>> history = [
      {"role": "system", "content": "Ты — ИИ-помощник, специалист по flutter, dart, LLM, api. Тебя используют на презентации в вузе для одногруппников программистов. Не представляйся, отвечай кратко, не расписывая"}
    ];

    for (var msg in _messages) {
      history.add({
        "role": msg.senderId == 0 ? "user" : "assistant",
        "content": msg.text,
      });
    }
    return history;
  }

  List<ChatMessage> get allMessages => _messages;
}