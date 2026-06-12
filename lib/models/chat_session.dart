import 'package:hive/hive.dart';
import 'chat_message.dart';

part 'chat_session.g.dart';

@HiveType(typeId: 2)
class ChatSession {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final DateTime createTime;
  @HiveField(3)
  final DateTime updateTime;
  @HiveField(4)
  final List<ChatMessage> messages;
  @HiveField(5)
  final String? draftInput;

  ChatSession({
    required this.id,
    required this.title,
    DateTime? createTime,
    DateTime? updateTime,
    this.messages = const [],
    this.draftInput,
  }) : createTime = createTime ?? DateTime.now(),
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
