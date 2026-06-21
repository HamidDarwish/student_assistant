import 'package:flutter/material.dart';
import '../../../core/theme/neumorphism.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSend;
  final bool isLoading;
  final bool isDark;

  const ChatInput({
    super.key,
    required this.onSend,
    required this.isLoading,
    required this.isDark,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isLoading) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark
        ? NeumorphismTheme.darkText
        : NeumorphismTheme.lightText;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: NeumorphismTheme.neuInner(
                isDark: widget.isDark,
                radius: 20,
              ),
              child: TextField(
                controller: _controller,
                textDirection: TextDirection.rtl,
                maxLines: 3,
                minLines: 1,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  color: textColor,
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  hintText: 'سوال خود را بنویسید...',
                  hintStyle: TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: textColor.withOpacity(0.4),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(14),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 52,
              height: 52,
              decoration: NeumorphismTheme.neuBox(
                isDark: widget.isDark,
                isCircle: true,
                isPressed: widget.isLoading,
              ),
              child: widget.isLoading
                  ? const Padding(
                padding: EdgeInsets.all(14),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: NeumorphismTheme.lightPrimary,
                ),
              )
                  : const Icon(
                Icons.send_rounded,
                color: NeumorphismTheme.lightPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}