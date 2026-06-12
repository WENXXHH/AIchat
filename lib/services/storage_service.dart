import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/chat_session.dart';
import '../models/chat_message.dart';

class StorageService {
  static const String _sessionsBox = 'sessions';
  static const String _draftsBox = 'drafts';

  Future<void> init() async {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocumentDir.path);
  }

  Future<void> registerAdapters() async {
    Hive.registerAdapter(MessageRoleAdapter());
    Hive.registerAdapter(ChatMessageAdapter());
    Hive.registerAdapter(ChatSessionAdapter());
  }

  Future<void> openBoxes() async {
    await Hive.openBox<ChatSession>(_sessionsBox);
    await Hive.openBox<String>(_draftsBox);
  }

  Box<ChatSession> get _sessionBox => Hive.box<ChatSession>(_sessionsBox);
  Box<String> get _draftBox => Hive.box<String>(_draftsBox);

  Future<void> saveSession(ChatSession session) async {
    await _sessionBox.put(session.id, session);
  }

  Future<void> saveAllSessions(List<ChatSession> sessions) async {
    final Map<String, ChatSession> sessionMap = {
      for (var session in sessions) session.id: session,
    };
    await _sessionBox.putAll(sessionMap);
  }

  List<ChatSession> getAllSessions() {
    return _sessionBox.values.toList()
      ..sort((a, b) => b.updateTime.compareTo(a.updateTime));
  }

  ChatSession? getSession(String id) {
    return _sessionBox.get(id);
  }

  Future<void> deleteSession(String id) async {
    await _sessionBox.delete(id);
    await _draftBox.delete(id);
  }

  Future<void> clearAllSessions() async {
    await _sessionBox.clear();
    await _draftBox.clear();
  }

  Future<void> saveDraftInput(String sessionId, String draft) async {
    await _draftBox.put(sessionId, draft);
  }

  String? getDraftInput(String sessionId) {
    return _draftBox.get(sessionId);
  }

  Future<void> deleteDraftInput(String sessionId) async {
    await _draftBox.delete(sessionId);
  }

  Future<void> close() async {
    await Hive.close();
  }
}
