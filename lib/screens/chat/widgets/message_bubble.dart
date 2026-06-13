import 'package:flutter/material.dart';
import '../../../core/theme/neumorphism.dart';
import '../../../data/models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isDark;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: NeumorphismTheme.neuBox(
                isDark: isDark,
                isCircle: true,
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 18,
                color: NeumorphismTheme.lightPrimary,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser
                    ? NeumorphismTheme.lightPrimary
                    : isDark
                    ? NeumorphismTheme.darkBackground
                    : NeumorphismTheme.lightBackground,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                boxShadow: isUser
                    ? []
                    : [
                  BoxShadow(
                    color: isDark
                        ? NeumorphismTheme.darkShadowDark
                        : NeumorphismTheme.lightShadowDark,
                    offset: const Offset(4, 4),
                    blurRadius: 8,
                  ),
                  BoxShadow(
                    color: isDark
                        ? NeumorphismTheme.darkShadowLight
                        : NeumorphismTheme.lightShadowLight,
                    offset: const Offset(-4, -4),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Vazirmatn',
                  color: isUser
                      ? Colors.white
                      : isDark
                      ? NeumorphismTheme.darkText
                      : NeumorphismTheme.lightText,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}