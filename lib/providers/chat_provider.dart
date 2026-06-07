import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/mock_stream_service.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;
  bool _isGenerating = false;
  String _streamingText = '';
  final MockStreamService _mockService = MockStreamService();
  ChatService? _chatService;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isGenerating => _isGenerating;
  String get streamingText => _streamingText;

  void setChatService(ChatService chatService) {
    _chatService = chatService;
  }

  Future<void> sendMessageWithStream(
    String text,
    Function(ChatMessage userMessage) onUserMessageAdded,
    Function() onStreamComplete, {
    bool useMock = true,
  }) async {
    if (_isGenerating) return;
    
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      role: MessageRole.user,
    );
    _messages.add(userMessage);
    notifyListeners();
    onUserMessageAdded(userMessage);
    
    if (useMock) {
      await _startMockStream(text);
    } else {
      await _startApiStream(text);
    }
    onStreamComplete();
  }

  Future<void> sendMessageWithApi(
    String text,
    Function(ChatMessage userMessage) onUserMessageAdded,
    Function() onStreamComplete,
  ) async {
    if (_isLoading || _chatService == null) return;
    
    setLoading(true);
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      role: MessageRole.user,
    );
    _messages.add(userMessage);
    notifyListeners();
    onUserMessageAdded(userMessage);
    
    try {
      final response = await _chatService!.sendMessage(text, _messages);
      final aiMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: response,
        role: MessageRole.assistant,
        isStreaming: false,
      );
      _messages.add(aiMessage);
      notifyListeners();
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
      onStreamComplete();
    }
  }

  Future<void> _startMockStream(String userMessage) async {
    _isGenerating = true;
    _streamingText = '';
    
    final aiMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: '',
      role: MessageRole.assistant,
      isStreaming: true,
    );
    _messages.add(aiMessage);
    notifyListeners();
    
    // 使用 await for 等待流完成，与 API 模式保持一致
    await for (final char in _mockService.generateStream(userMessage)) {
      _streamingText += char;
      _updateLastAssistantMessage();
    }
    _endStream();
  }

  Future<void> _startApiStream(String userMessage) async {
    if (_chatService == null) {
      await _startMockStream(userMessage);
      return;
    }
    
    _isGenerating = true;
    _streamingText = '';
    
    final aiMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: '',
      role: MessageRole.assistant,
      isStreaming: true,
    );
    _messages.add(aiMessage);
    notifyListeners();
    
    try {
      final history = _messages.sublist(0, _messages.length - 2);
      await for (final chunk in _chatService!.sendMessageStream(userMessage, history)) {
        _streamingText += chunk;
        _updateLastAssistantMessage();
      }
    } catch (e) {
      setError(e.toString());
    } finally {
      _endStream();
    }
  }

  void _updateLastAssistantMessage() {
    if (_messages.isNotEmpty && _messages.last.role == MessageRole.assistant) {
      final lastMessage = _messages.last;
      _messages[_messages.length - 1] = ChatMessage(
        id: lastMessage.id,
        content: _streamingText,
        role: MessageRole.assistant,
        createTime: lastMessage.createTime,
        isStreaming: true,
      );
      notifyListeners();
    }
  }

  void _endStream() {
    _isGenerating = false;
    if (_messages.isNotEmpty && _messages.last.role == MessageRole.assistant) {
      final lastMessage = _messages.last;
      _messages[_messages.length - 1] = ChatMessage(
        id: lastMessage.id,
        content: lastMessage.content,
        role: MessageRole.assistant,
        createTime: lastMessage.createTime,
        isStreaming: false,
      );
    }
    _streamingText = '';
    notifyListeners();
  }

  void addMessage(ChatMessage message) {
    _messages.add(message);
    notifyListeners();
  }

  void updateMessage(String id, String content) {
    final index = _messages.indexWhere((m) => m.id == id);
    if (index != -1) {
      _messages[index] = ChatMessage(
        id: id,
        content: content,
        role: _messages[index].role,
        createTime: _messages[index].createTime,
        isStreaming: _messages[index].isStreaming,
      );
      notifyListeners();
    }
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }

  void setMessages(List<ChatMessage> messages) {
    _messages = List.from(messages);
    // 重置流式状态
    _isGenerating = false;
    _streamingText = '';
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }
}
