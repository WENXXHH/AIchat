enum MessageRole {
  user,
  assistant,
}

class ChatMessage {
  final String id;
  final String content;
  final MessageRole role;
  final DateTime createTime;
  final bool isStreaming;

  ChatMessage({
    required this.id,
    required this.content,
    required this.role,
    DateTime? createTime,
    this.isStreaming = false,
  }) : createTime = createTime ?? DateTime.now();

  bool get isUser => role == MessageRole.user;
}