import 'package:flutter/foundation.dart';
import '../models/chat_session.dart';
import '../models/chat_message.dart';

class SessionProvider extends ChangeNotifier {
  List<ChatSession> _sessions = [];
  ChatSession? _currentSession;

  List<ChatSession> get sessions => _sessions;
  ChatSession? get currentSession => _currentSession;

  void createSession(String title) {
    final session = ChatSession(
      id: DateTime.now().toString(),
      title: title,
    );
    _sessions.insert(0, session);
    _currentSession = session;
    notifyListeners();
  }

  void deleteSession(String id) {
    _sessions.removeWhere((session) => session.id == id);
    if (_currentSession?.id == id) {
      _currentSession = _sessions.isNotEmpty ? _sessions[0] : null;
    }
    notifyListeners();
  }

  void selectSession(String id) {
    final session = _sessions.firstWhere((s) => s.id == id);
    _currentSession = session;
    notifyListeners();
  }

  void updateSessionTitle(String id, String title) {
    final index = _sessions.indexWhere((s) => s.id == id);
    if (index != -1) {
      _sessions[index] = _sessions[index].copyWith(title: title);
      if (_currentSession?.id == id) {
        _currentSession = _sessions[index];
      }
      notifyListeners();
    }
  }

  void addMessageToSession(String sessionId, ChatMessage message) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final updatedMessages = List<ChatMessage>.from(_sessions[index].messages)
        ..add(message);
      _sessions[index] = _sessions[index].copyWith(
        messages: updatedMessages,
        updateTime: DateTime.now(),
      );
      if (_currentSession?.id == sessionId) {
        _currentSession = _sessions[index];
      }
      notifyListeners();
    }
  }

  void sortSessions() {
    _sessions.sort((a, b) => b.updateTime.compareTo(a.updateTime));
    notifyListeners();
  }
}