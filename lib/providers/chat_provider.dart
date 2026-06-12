import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/mock_stream_service.dart';
import '../services/chat_service.dart';

/// 聊天状态管理类 - 负责管理聊天消息、加载状态、流式输出
class ChatProvider extends ChangeNotifier {
  List<ChatMessage> _messages = []; // 当前会话的消息列表
  bool _isLoading = false; // 非流式请求的加载状态
  String? _error; // 错误信息
  bool _isGenerating = false; // 流式生成中的标志
  String _streamingText = ''; // 当前流式输出的文本缓存
  final MockStreamService _mockService = MockStreamService(); // Mock服务
  ChatService? _chatService; // 真实API服务
  StreamSubscription? _currentStreamSubscription; // 当前流式订阅（用于取消）
  bool _isDisposed = false; // 是否已释放标志

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isGenerating => _isGenerating;
  String get streamingText => _streamingText;

  /// 设置聊天服务实例
  void setChatService(ChatService chatService) {
    _chatService = chatService;
  }

  /// 发送消息并处理流式响应
  /// [text] - 用户输入的消息内容
  /// [onUserMessageAdded] - 用户消息添加后的回调
  /// [onStreamComplete] - 流式输出完成后的回调
  /// [useMock] - 是否使用Mock模式
  Future<void> sendMessageWithStream(
    String text,
    Function(ChatMessage userMessage) onUserMessageAdded,
    Function() onStreamComplete, {
    bool useMock = true,
  }) async {
    if (_isGenerating) return; // 防止重复请求

    // 创建用户消息
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      role: MessageRole.user,
    );
    _messages.add(userMessage);
    notifyListeners();
    onUserMessageAdded(userMessage);

    // 根据模式选择服务
    if (useMock) {
      await _startMockStream(text);
    } else {
      await _startApiStream(text);
    }
    onStreamComplete();
  }

  /// 发送消息（非流式，已废弃，保留兼容）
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

  /// 启动Mock流式输出
  Future<void> _startMockStream(String userMessage) async {
    _isGenerating = true;
    _streamingText = '';

    // 创建空的AI消息占位
    final aiMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: '',
      role: MessageRole.assistant,
      isStreaming: true,
    );
    _messages.add(aiMessage);
    notifyListeners();

    // 逐字符接收Mock响应
    _currentStreamSubscription = _mockService
        .generateStream(userMessage)
        .listen(
          (char) {
            _streamingText += char;
            _updateLastAssistantMessage();
          },
          onDone: () {
            _endStream();
          },
          onError: (error) {
            setError(error.toString());
            _endStream();
          },
        );
    await _currentStreamSubscription?.asFuture();
  }

  /// 启动API流式输出
  Future<void> _startApiStream(String userMessage) async {
    if (_chatService == null) {
      await _startMockStream(userMessage);
      return;
    }

    _isGenerating = true;
    _streamingText = '';

    // 创建空的AI消息占位
    final aiMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: '',
      role: MessageRole.assistant,
      isStreaming: true,
    );
    _messages.add(aiMessage);
    notifyListeners();

    try {
      // 构建历史消息（排除刚添加的用户消息和AI占位消息）
      final history = _messages.sublist(0, _messages.length - 2);
      _currentStreamSubscription = _chatService!
          .sendMessageStream(userMessage, history)
          .listen(
            (chunk) {
              _streamingText += chunk;
              _updateLastAssistantMessage();
            },
            onDone: () {
              _endStream();
            },
            onError: (error) {
              setError(error.toString());
              _endStream();
            },
          );
      await _currentStreamSubscription?.asFuture();
    } catch (e) {
      setError(e.toString());
      _endStream();
    }
  }

  /// 更新最后一条AI消息的内容（流式输出时调用）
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

  /// 结束流式输出，更新消息状态
  void _endStream() {
    _isGenerating = false;
    _currentStreamSubscription?.cancel();
    _currentStreamSubscription = null;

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
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  /// 取消当前正在进行的流式请求
  void cancelStream() {
    _currentStreamSubscription?.cancel();
    _currentStreamSubscription = null;
    if (_isGenerating) {
      _endStream();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    cancelStream();
    _messages.clear();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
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

  /// 重新生成消息 - 重新发送最后一条用户消息
  /// [onUserMessageAdded] - 用户消息添加后的回调（用于保存会话）
  /// [onStreamComplete] - 流式输出完成后的回调
  /// [useMock] - 是否使用Mock模式
  Future<void> regenerateMessage(
    Function(ChatMessage userMessage) onUserMessageAdded,
    Function() onStreamComplete, {
    bool useMock = true,
  }) async {
    if (_messages.isEmpty) return;

    // 找到最后一条用户消息
    final userMessageIndex = _messages.lastIndexWhere(
      (m) => m.role == MessageRole.user,
    );
    if (userMessageIndex == -1) return;

    final userMessage = _messages[userMessageIndex];

    // 删除该用户消息之后的所有消息（包括AI回复）
    _messages = _messages.sublist(0, userMessageIndex + 1);

    // 清除错误状态
    _error = null;

    notifyListeners();

    // 重新发送消息
    await sendMessageWithStream(
      userMessage.content,
      onUserMessageAdded,
      onStreamComplete,
      useMock: useMock,
    );
  }
}
