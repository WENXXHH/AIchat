import 'package:flutter/material.dart';

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 根据主题模式动态调整圆点颜色
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDarkMode ? Colors.white : Colors.grey[800]!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final delay = index * 0.25;
            final value = (_controller.value + delay) % 1.0;

            double scale;
            if (value < 0.4) {
              scale = 0.5 + value * 1.25;
            } else {
              scale = 1.0 - (value - 0.4) * 1.25;
            }

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              child: SizedBox(
                width: 8 * scale,
                height: 8 * scale,
                child: Container(
                  decoration: BoxDecoration(
                    color: baseColor.withValues(alpha: 0.6 + 0.4 * scale),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
