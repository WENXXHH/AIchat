import 'package:flutter/material.dart';

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSend;
  final ValueChanged<String>? onTextChanged;
  final bool isDisabled;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    this.onTextChanged,
    this.isDisabled = false,
  });

  void _handleSend() {
    if (isDisabled) return;
    final text = controller.text.trim();
    if (text.isNotEmpty) {
      print('发送: $text');
      onSend(text);
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: controller,
                enabled: !isDisabled,
                decoration: const InputDecoration(
                  hintText: '发送消息...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                maxLines: 6,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSend(),
                onChanged: onTextChanged,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 发送按钮：禁用状态显示加载动画
          SizedBox(
            width: 48,
            height: 48,
            child: isDisabled
                ? Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _handleSend,
                  ),
          ),
        ],
      ),
    );
  }
}
