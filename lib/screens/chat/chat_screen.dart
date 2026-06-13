import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/neumorphism.dart';
import '../../services/gemma_service.dart';
import '../../data/models/chat_message.dart';
import 'widgets/chat_input.dart';
import 'widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(content: text.trim(), role: MessageRole.user));
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final response = await GemmaService.generate(prompt: text.trim());

      setState(() {
        _messages.add(ChatMessage(content: response, role: MessageRole.assistant));
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(content: 'خطا در ارسال پیام', role: MessageRole.assistant));
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? NeumorphismTheme.darkBackground
        : NeumorphismTheme.lightBackground;
    final textColor = isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _messages.isEmpty && !_isLoading
                  ? Center(
                      child: Text(
                        'با هوش مصنوعی صحبت کنید',
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          color: textColor.withOpacity(0.6),
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: _messages.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _messages.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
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
                                Text(
                                  'در حال فکر کردن...',
                                  style: TextStyle(
                                    fontFamily: 'Vazirmatn',
                                    color: textColor.withOpacity(0.6),
                                  ),
                                )
                                    .animate(onPlay: (c) => c.repeat())
                                    .fadeIn(duration: 600.ms)
                                    .then()
                                    .fadeOut(duration: 600.ms),
                              ],
                            ),
                          );
                        }

                        return MessageBubble(
                          message: _messages[index],
                          isDark: isDark,
                        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
                      },
                    ),
            ),
            ChatInput(
              onSend: _sendMessage,
              isLoading: _isLoading,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}