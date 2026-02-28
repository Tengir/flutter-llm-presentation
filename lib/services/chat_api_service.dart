abstract class ChatApiService {
  Future<String> sendMessage(List<Map<String, String>> history);
}