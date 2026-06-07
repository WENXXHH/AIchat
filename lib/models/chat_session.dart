import 'chat_message.dart';

class ChatSession {
  final String id;
  final String title;
  final DateTime createTime;
  final DateTime updateTime;
  final List<ChatMessage> messages;
  final String? draftInput;

  ChatSession({
    required this.id,
    required this.title,
    DateTime? createTime,
    DateTime? updateTime,
    this.messages = const [],
    this.draftInput,
  })  : createTime = createTime ?? DateTime.now(),
        updateTime = updateTime ?? DateTime.now();

  ChatSession copyWith({
    String? id,
    String? title,
    DateTime? createTime,
    DateTime? updateTime,
    List<ChatMessage>? messages,
    String? draftInput,
  }) {
    return ChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
      messages: messages ?? this.messages,
      draftInput: draftInput ?? this.draftInput,
    );
  }
}
