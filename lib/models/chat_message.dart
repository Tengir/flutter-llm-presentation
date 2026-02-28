class ChatMessage {
  final String text;
  final DateTime dateTime;
  final int senderId; // 0 - пользователь, 1 - бот

  ChatMessage({
    required this.text,
    required this.dateTime,
    required this.senderId,
  });
}