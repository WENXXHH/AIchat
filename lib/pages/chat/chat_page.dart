import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/input/chat_input_bar.dart';
import '../../widgets/drawer/session_drawer.dart';
import '../../models/chat_message.dart';
import '../../services/chat_service.dart';

/// 聊天页面 - 主聊天界面，支持多会话切换、状态保留、流式消息展示
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController(); // 消息列表滚动控制器
  final Map<String, TextEditingController> _controllers =
      {}; // 每个会话独立的输入控制器（状态保留）
  String? _lastSessionId; // 上一个会话ID，用于检测会话切换
  bool _useMock = true; // 是否使用Mock模式
  bool _userScrolledAwayFromBottom = false; // 用户是否手动滚动离开底部

  @override
  bool get wantKeepAlive => true; // 保持页面状态

  @override
  void initState() {
    super.initState();
    // 监听滚动位置，判断用户是否在底部
    _scrollController.addListener(_onScroll);
  }

  /// 监听滚动位置，判断用户是否手动离开底部
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    final currentPixels = _scrollController.position.pixels;
    const threshold = 200.0; // 阈值：距离底部200像素以内视为"在底部"

    // 如果用户滚动远离底部（超过阈值），标记状态
    // 如果用户在底部范围内（maxScrollExtent - currentPixels <= threshold），重置状态
    if (maxScrollExtent - currentPixels > threshold) {
      _userScrolledAwayFromBottom = true;
    } else {
      _userScrolledAwayFromBottom = false;
    }
  }

  /// 自动滚动到底部（仅当用户在底部时才触发）
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && !_userScrolledAwayFromBottom) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// 发送消息处理
  void _handleSend(String text) async {
    final sessionProvider = Provider.of<SessionProvider>(
      context,
      listen: false,
    );
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    await chatProvider.sendMessageWithStream(
      text,
      (userMessage) {
        _saveUserMessage(sessionProvider, chatProvider, userMessage);
      },
      () {
        _saveAiMessage(sessionProvider, chatProvider);
      },
      useMock: _useMock,
    );
  }

  /// 保存用户消息到会话
  void _saveUserMessage(
    SessionProvider sessionProvider,
    ChatProvider chatProvider,
    ChatMessage userMessage,
  ) {
    if (sessionProvider.currentSession != null) {
      sessionProvider.addMessageToSession(
        sessionProvider.currentSession!.id,
        userMessage,
      );

      // 如果是会话的第一条消息，设置会话标题
      if (sessionProvider.currentSession!.messages.length == 1) {
        String title = userMessage.content;
        if (title.length > 20) {
          title = '${title.substring(0, 20)}...';
        }
        sessionProvider.updateSessionTitle(
          sessionProvider.currentSession!.id,
          title,
        );
      }
    }
  }

  /// 保存AI回复消息到会话
  void _saveAiMessage(
    SessionProvider sessionProvider,
    ChatProvider chatProvider,
  ) {
    if (sessionProvider.currentSession != null &&
        chatProvider.messages.isNotEmpty) {
      final lastMessage = chatProvider.messages.last;
      if (lastMessage.role == MessageRole.assistant) {
        sessionProvider.addMessageToSession(
          sessionProvider.currentSession!.id,
          lastMessage,
        );
      }
    }
  }

  /// 获取指定会话的输入控制器（懒创建）
  TextEditingController _getController(String sessionId) {
    if (!_controllers.containsKey(sessionId)) {
      _controllers[sessionId] = TextEditingController();
    }
    return _controllers[sessionId]!;
  }

  /// 处理会话切换 - 保存当前输入草稿，加载新会话消息
  void _handleSessionChange(
    SessionProvider sessionProvider,
    ChatProvider chatProvider,
  ) {
    if (sessionProvider.currentSession != null) {
      final currentSessionId = sessionProvider.currentSession!.id;

      // 切换会话时保存原会话的输入草稿
      if (_lastSessionId != null && _lastSessionId != currentSessionId) {
        final lastController = _getController(_lastSessionId!);
        sessionProvider.updateSessionDraftInput(
          _lastSessionId!,
          lastController.text,
        );
      }

      // 加载新会话的消息和输入草稿
      if (_lastSessionId != currentSessionId) {
        _lastSessionId = currentSessionId;
        chatProvider.setMessages(sessionProvider.currentSession!.messages);

        final controller = _getController(currentSessionId);
        final draftInput = sessionProvider.currentSession?.draftInput ?? '';
        if (controller.text != draftInput) {
          controller.text = draftInput;
        }
      }
    }
  }

  /// 监听输入框变化，实时保存草稿
  void _handleTextChange(String text) {
    final sessionProvider = Provider.of<SessionProvider>(
      context,
      listen: false,
    );
    if (sessionProvider.currentSession != null) {
      sessionProvider.updateSessionDraftInput(
        sessionProvider.currentSession!.id,
        text,
      );
    }
  }

  /// 构建空页面（欢迎页面）
  Widget _buildEmptyPage(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(
              Icons.message,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text('今天想聊些什么？', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(
            '我可以帮您解答问题、撰写文章、编写代码等',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建错误页面
  Widget _buildErrorPage(BuildContext context, ChatProvider chatProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: 24),
          Text('连接失败', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            chatProvider.error ?? '未知错误',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _handleRegenerate(context),
            icon: const Icon(Icons.refresh),
            label: const Text('重新生成'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// 处理重新生成消息
  void _handleRegenerate(BuildContext context) async {
    final sessionProvider = Provider.of<SessionProvider>(
      context,
      listen: false,
    );
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    await chatProvider.regenerateMessage(
      (userMessage) {
        _saveUserMessage(sessionProvider, chatProvider, userMessage);
      },
      () {
        _saveAiMessage(sessionProvider, chatProvider);
      },
      useMock: _useMock,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final chatService = Provider.of<ChatService>(context, listen: false);
    chatProvider.setChatService(chatService);
  }

  @override
  void didUpdateWidget(covariant ChatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('AIChat'),
        actions: [
          Switch(
            value: !_useMock,
            onChanged: (value) {
              setState(() {
                _useMock = !value;
              });
            },
            activeThumbColor: Theme.of(context).colorScheme.primary,
          ),
          Text(_useMock ? 'Mock' : 'API'),
          const SizedBox(width: 16),
        ],
      ),
      drawer: const SessionDrawer(),
      resizeToAvoidBottomInset: true,
      body: Consumer<SessionProvider>(
        builder: (context, sessionProvider, child) {
          final chatProvider = Provider.of<ChatProvider>(
            context,
            listen: false,
          );
          _handleSessionChange(sessionProvider, chatProvider);

          final currentSessionId = sessionProvider.currentSession?.id ?? '';
          final inputController = _getController(currentSessionId);

          return Column(
            children: [
              Expanded(
                child: Consumer<ChatProvider>(
                  builder: (context, chatProvider, child) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _scrollToBottom(),
                    );
                    final messages = chatProvider.messages;

                    if (chatProvider.error != null) {
                      return _buildErrorPage(context, chatProvider);
                    }

                    if (messages.isEmpty) {
                      return _buildEmptyPage(context);
                    }

                    return ListView.builder(
                      key: PageStorageKey(currentSessionId),
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        return MessageBubble(message: messages[index]);
                      },
                    );
                  },
                ),
              ),
              Consumer<ChatProvider>(
                builder: (context, chatProvider, child) {
                  if (chatProvider.error != null) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Row(
                        children: [
                          Icon(
                            Icons.error,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(chatProvider.error!)),
                          IconButton(
                            icon: const Icon(Icons.refresh),
                            onPressed: () => _handleRegenerate(context),
                          ),
                        ],
                      ),
                    );
                  }
                  return ChatInputBar(
                    controller: inputController,
                    onSend: _handleSend,
                    onTextChanged: _handleTextChange,
                    isDisabled:
                        chatProvider.isLoading || chatProvider.isGenerating,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
