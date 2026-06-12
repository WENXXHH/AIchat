import 'package:flutter/foundation.dart';
import '../models/chat_session.dart';
import '../models/chat_message.dart';
import '../services/storage_service.dart';

/// 会话状态管理类 - 负责管理多个聊天会话的创建、切换、删除等操作
class SessionProvider extends ChangeNotifier {
  List<ChatSession> _sessions = []; // 会话列表
  ChatSession? _currentSession; // 当前活跃会话
  final StorageService _storageService;

  SessionProvider({StorageService? storageService})
    : _storageService = storageService ?? StorageService() {
    _loadSessions();
  }

  List<ChatSession> get sessions => _sessions;
  ChatSession? get currentSession => _currentSession;

  Future<void> _loadSessions() async {
    _sessions = _storageService.getAllSessions();
    if (_sessions.isEmpty) {
      createSession('新会话');
    } else {
      _currentSession = _sessions[0];
    }
    notifyListeners();
  }

  Future<void> _saveAllSessions() async {
    await _storageService.saveAllSessions(_sessions);
  }

  /// 创建新会话
  void createSession(String title) {
    final session = ChatSession(id: DateTime.now().toString(), title: title);
    _sessions.insert(0, session); // 插入到列表头部
    _currentSession = session;
    _saveAllSessions();
    notifyListeners();
  }

  /// 删除指定会话
  void deleteSession(String id) {
    _sessions.removeWhere((session) => session.id == id);
    // 如果删除的是当前会话，切换到第一个会话或null
    if (_currentSession?.id == id) {
      _currentSession = _sessions.isNotEmpty ? _sessions[0] : null;
    }
    _saveAllSessions();
    notifyListeners();
  }

  /// 切换到指定会话
  void selectSession(String id) {
    final session = _sessions.firstWhere((s) => s.id == id);
    _currentSession = session;
    notifyListeners();
  }

  /// 更新会话标题
  void updateSessionTitle(String id, String title) {
    final index = _sessions.indexWhere((s) => s.id == id);
    if (index != -1) {
      _sessions[index] = _sessions[index].copyWith(title: title);
      if (_currentSession?.id == id) {
        _currentSession = _sessions[index];
      }
      _saveAllSessions();
      notifyListeners();
    }
  }

  /// 向指定会话添加消息
  void addMessageToSession(String sessionId, ChatMessage message) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final updatedMessages = List<ChatMessage>.from(_sessions[index].messages)
        ..add(message);
      _sessions[index] = _sessions[index].copyWith(
        messages: updatedMessages,
        updateTime: DateTime.now(), // 更新时间戳
      );
      if (_currentSession?.id == sessionId) {
        _currentSession = _sessions[index];
      }
      _saveAllSessions();
      notifyListeners();
    }
  }

  /// 更新会话的输入草稿（用于状态保留）
  void updateSessionDraftInput(String sessionId, String draftInput) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      _sessions[index] = _sessions[index].copyWith(draftInput: draftInput);
      if (_currentSession?.id == sessionId) {
        _currentSession = _sessions[index];
      }
      _saveAllSessions();
      notifyListeners();
    }
  }

  /// 按更新时间排序会话（最新的在前）
  void sortSessions() {
    _sessions.sort((a, b) => b.updateTime.compareTo(a.updateTime));
    notifyListeners();
  }
}
