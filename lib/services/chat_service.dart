import '../models/chat_message.dart';
import '../core/network/deepseek_api.dart';

class ChatService {
  final DeepSeekApi _deepSeekApi;
  
  ChatService([DeepSeekApi? deepSeekApi]) : _deepSeekApi = deepSeekApi ?? DeepSeekApi();
  
  Future<String> sendMessage(String text, List<ChatMessage> history) async {
    final messages = List<ChatMessage>.from(history);
    messages.add(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      role: MessageRole.user,
    ));
    
    try {
      return await _deepSeekApi.chat(messages, stream: false);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }
  
  Stream<String> sendMessageStream(String text, List<ChatMessage> history) async* {
    final messages = List<ChatMessage>.from(history);
    messages.add(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      role: MessageRole.user,
    ));
    
    try {
      await for (final chunk in _deepSeekApi.chatStream(messages)) {
        yield chunk;
      }
    } catch (e) {
      throw Exception('Stream failed: $e');
    }
  }
}
