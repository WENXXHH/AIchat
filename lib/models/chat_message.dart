import 'package:hive/hive.dart';

part 'chat_message.g.dart';

@HiveType(typeId: 0)
enum MessageRole {
  @HiveField(0)
  user,
  @HiveField(1)
  assistant,
}

@HiveType(typeId: 1)
class ChatMessage {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String content;
  @HiveField(2)
  final MessageRole role;
  @HiveField(3)
  final DateTime createTime;
  @HiveField(4)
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
