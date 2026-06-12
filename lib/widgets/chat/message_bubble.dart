import 'package:flutter/material.dart';
import '../../models/chat_message.dart';
import 'typing_indicator.dart';
import 'markdown_message.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser
              ? isDark
                    ? const Color(0xFF10A37F)
                    : const Color(0xFFDCF8C6)
              : isDark
              ? const Color(0xFF343541)
              : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser
                ? const Radius.circular(16)
                : const Radius.circular(4),
            bottomRight: isUser
                ? const Radius.circular(4)
                : const Radius.circular(16),
          ),
        ),
        child: isUser
            ? Text(
                message.content,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              )
            : _buildAssistantBubble(isDark),
      ),
    );
  }

  Widget _buildAssistantBubble(bool isDark) {
    if (message.isStreaming && message.content.isEmpty) {
      return const TypingIndicator();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(child: MarkdownMessage(content: message.content)),
        if (message.isStreaming)
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 2),
            child: _BlinkingCursor(isDark: isDark),
          ),
      ],
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  final bool isDark;

  const _BlinkingCursor({required this.isDark});

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value < 0.5 ? 1.0 : 0.0,
          child: Text(
            '▌',
            style: TextStyle(
              color: widget.isDark ? Colors.white70 : Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
        );
      },
    );
  }
}
