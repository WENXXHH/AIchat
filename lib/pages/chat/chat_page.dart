import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/input/chat_input_bar.dart';
import '../../widgets/drawer/session_drawer.dart';
import '../../models/chat_message.dart';
import '../../services/chat_service.dart';


class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ScrollController _scrollController = ScrollController();
  String? _lastSessionId;
  bool _useMock = true;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend(String text) async {
    final sessionProvider = Provider.of<SessionProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    
    await chatProvider.sendMessageWithStream(text, (userMessage) {
      _saveUserMessage(sessionProvider, chatProvider, userMessage);
    }, () {
      _saveAiMessage(sessionProvider, chatProvider);
    }, useMock: _useMock);
  }

  void _saveUserMessage(SessionProvider sessionProvider, ChatProvider chatProvider, ChatMessage userMessage) {
    if (sessionProvider.currentSession != null) {
      sessionProvider.addMessageToSession(
        sessionProvider.currentSession!.id, 
        userMessage,
      );
      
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

  void _saveAiMessage(SessionProvider sessionProvider, ChatProvider chatProvider) {
    if (sessionProvider.currentSession != null && chatProvider.messages.isNotEmpty) {
      final lastMessage = chatProvider.messages.last;
      if (lastMessage.role == MessageRole.assistant) {
        sessionProvider.addMessageToSession(
          sessionProvider.currentSession!.id, 
          lastMessage,
        );
      }
    }
  }

  void _handleSessionChange(SessionProvider sessionProvider, ChatProvider chatProvider) {
    if (sessionProvider.currentSession != null) {
      if (_lastSessionId != sessionProvider.currentSession!.id) {
        _lastSessionId = sessionProvider.currentSession!.id;
        chatProvider.setMessages(sessionProvider.currentSession!.messages);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final chatService = Provider.of<ChatService>(context, listen: false);
    chatProvider.setChatService(chatService);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DeepSeek Chat'),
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
          final chatProvider = Provider.of<ChatProvider>(context, listen: false);
          _handleSessionChange(sessionProvider, chatProvider);
          
          return Column(
            children: [
              Expanded(
                child: Consumer<ChatProvider>(
                  builder: (context, chatProvider, child) {
                    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                    final messages = chatProvider.messages;
                    if (messages.isEmpty) {
                      return const Center(child: Text('开始聊天吧'));
                    }
                    return ListView.builder(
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
                      color: Colors.red[100],
                      child: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(child: Text(chatProvider.error!)),
                          IconButton(
                            icon: const Icon(Icons.refresh),
                            onPressed: () => chatProvider.setError(null),
                          ),
                        ],
                      ),
                    );
                  }
                  return ChatInputBar(
                    onSend: _handleSend,
                    isDisabled: chatProvider.isLoading || chatProvider.isGenerating,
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
