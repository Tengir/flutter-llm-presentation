import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../logic/chat_context_manager.dart';
import '../services/chat_api_service.dart';
import '../services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ChatContextManager _contextManager = ChatContextManager();

  // Зависим от интерфейса
  late final ChatApiService _apiService;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    // Инициализируем конкретный сервис (сюда вставить API-ключ)
    _apiService = GeminiService("API key");
  }

  void _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isTyping) return;

    _controller.clear();

    setState(() {
      _contextManager.addMessage(ChatMessage(text: text, dateTime: DateTime.now(), senderId: 0));
      _isTyping = true;
    });

    // Получаем историю и отправляем в API
    final response = await _apiService.sendMessage(_contextManager.prepareHistoryForApi());

    setState(() {
      _contextManager.addMessage(ChatMessage(text: response, dateTime: DateTime.now(), senderId: 1));
      _isTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = _contextManager.allMessages;

    return Scaffold(
      appBar: AppBar(title: const Text("AI Mentor Chat"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: false,
              itemCount: messages.length,
              itemBuilder: (context, index) => MessageBubble(message: messages[index]),
            ),
          ),
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("Бот печатает...", style: TextStyle(color: Colors.grey)),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: !_isTyping,
              decoration: const InputDecoration(hintText: "Напишите сообщение...", border: OutlineInputBorder()),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _isTyping ? null : _handleSend,
            icon: const Icon(Icons.send, color: Colors.blueAccent),
          ),
        ],
      ),
    );
  }
}