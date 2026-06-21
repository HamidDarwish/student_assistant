import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/neumorphism.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/chat_message.dart';
import '../../data/database/db_helper.dart';
import '../../services/gemma_service.dart';
import '../../services/model_download_service.dart';
import 'widgets/message_bubble.dart';
import 'widgets/chat_input.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  bool _modelDownloaded = false;
  bool _isDownloading = false;
  double _downloadProgress = 0;
  String? _downloadError;

  @override
  void initState() {
    super.initState();
    _checkModel();
    _loadMessages();
  }

  Future<void> _checkModel() async {
    // درخواست permission
    await Permission.storage.request();
    await Permission.manageExternalStorage.request();

    final exists = await GemmaService.isModelDownloaded();
    if (mounted) setState(() => _modelDownloaded = exists);

    if (exists) {
      try {
        await GemmaService.initialize();
        if (mounted) setState(() => _modelDownloaded = true);
      } catch (e) {
        debugPrint('Model init error: $e');
        if (mounted) setState(() => _modelDownloaded = true);
      }
    }
  }

  Future<void> _loadMessages() async {
    final messages = await DbHelper.getMessages();
    if (mounted) setState(() => _messages.addAll(messages));
    _scrollToBottom();
  }

  Future<void> _startDownload() async {
    setState(() {
      _isDownloading = true;
      _downloadError = null;
      _downloadProgress = 0;
    });

    await ModelDownloadService.downloadModel(
      onProgress: (progress) {
        if (mounted) setState(() => _downloadProgress = progress);
      },
      onComplete: () async {
        if (mounted) {
          setState(() {
            _modelDownloaded = true;
            _isDownloading = false;
          });
          final welcomeMsg = ChatMessage(
            content: 'مدل آماده است! هر سوال درسی داری بپرس 🎓',
            role: MessageRole.assistant,
          );
          await DbHelper.insertMessage(welcomeMsg);
          setState(() => _messages.add(welcomeMsg));
          _scrollToBottom();
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            _downloadError = error;
            _isDownloading = false;
          });
        }
      },
    );
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final userMsg = ChatMessage(
      content: text.trim(),
      role: MessageRole.user,
    );
    setState(() {
      _messages.add(userMsg);
      _isLoading = true;
    });
    await DbHelper.insertMessage(userMsg);
    _scrollToBottom();

    try {
      final response = await GemmaService.generate(prompt: text.trim());
      final assistantMsg = ChatMessage(
        content: response,
        role: MessageRole.assistant,
      );
      await DbHelper.insertMessage(assistantMsg);
      if (mounted) {
        setState(() {
          _messages.add(assistantMsg);
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _clearChat() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('پاک کردن چت',
            style: TextStyle(fontFamily: 'Vazirmatn')),
        content: const Text('همه پیام‌ها پاک می‌شوند. مطمئن هستی؟',
            style: TextStyle(fontFamily: 'Vazirmatn')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو',
                style: TextStyle(fontFamily: 'Vazirmatn')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('پاک کن',
                style: TextStyle(
                    color: Colors.red, fontFamily: 'Vazirmatn')),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DbHelper.clearMessages();
      setState(() => _messages.clear());
    }
  }

  void _copyMessage(String content) {
    Clipboard.setData(ClipboardData(text: content));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('کپی شد',
            style: TextStyle(fontFamily: 'Vazirmatn')),
        duration: Duration(seconds: 1),
      ),
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
    isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText;
    final subColor = isDark
        ? NeumorphismTheme.darkTextSecondary
        : NeumorphismTheme.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('دستیار درسی',
            style: TextStyle(fontFamily: 'Vazirmatn')),
        actions: [
          if (_modelDownloaded)
            GestureDetector(
              onTap: _clearChat,
              child: Container(
                margin: const EdgeInsets.only(left: 16),
                padding: const EdgeInsets.all(8),
                decoration:
                NeumorphismTheme.neuBox(isDark: isDark, radius: 12),
                child: Icon(Icons.delete_outline_rounded,
                    color: textColor, size: 20),
              ),
            ),
        ],
      ),
      body: !_modelDownloaded
          ? _buildDownloadUI(isDark, textColor, subColor)
          : Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline_rounded,
                      size: 64,
                      color: textColor.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text(
                    'هر سوالی داری بپرس!',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      color: textColor.withOpacity(0.5),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              controller: _scrollController,
              itemCount:
              _messages.length + (_isLoading ? 1 : 0),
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
                              isDark: isDark, isCircle: true),
                          child: const Icon(
                              Icons.school_rounded,
                              size: 18,
                              color:
                              NeumorphismTheme.lightPrimary),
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
                return GestureDetector(
                  onLongPress: () =>
                      _copyMessage(_messages[index].content),
                  child: MessageBubble(
                    message: _messages[index],
                    isDark: isDark,
                  )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.1),
                );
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
    );
  }

  Widget _buildDownloadUI(
      bool isDark, Color textColor, Color subColor) {
    return SizedBox(
      height: MediaQuery.of(context).size.height - 120,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: NeumorphismTheme.neuBox(
                isDark: isDark, isCircle: true),
            child: Icon(
              _isDownloading
                  ? Icons.downloading_rounded
                  : Icons.download_rounded,
              size: 50,
              color: NeumorphismTheme.lightPrimary,
            ),
          ).animate().fadeIn().scale(),
          const SizedBox(height: 32),
          Text(
            'مدل AI لازم است',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Vazirmatn',
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _isDownloading
                  ? 'لطفاً صبر کنید...'
                  : 'فایل مدل را در Downloads گوشی بگذار:\n${AppConstants.modelFileName}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Vazirmatn',
                color: subColor,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 40),
          if (_isDownloading) ...[
            CircularPercentIndicator(
              radius: 70,
              lineWidth: 10,
              percent: _downloadProgress,
              center: Text(
                '${(_downloadProgress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Vazirmatn',
                  color: textColor,
                ),
              ),
              progressColor: NeumorphismTheme.lightPrimary,
              backgroundColor: isDark
                  ? NeumorphismTheme.darkShadowDark
                  : NeumorphismTheme.lightShadowDark,
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(height: 16),
            Text(
              'در حال آماده‌سازی — از این صفحه نروید',
              style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  color: subColor,
                  fontSize: 12),
            ),
          ] else if (_downloadError != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: NeumorphismTheme.neuInner(isDark: isDark),
                child: Text(
                  _downloadError!,
                  style: const TextStyle(
                      color: Colors.red, fontFamily: 'Vazirmatn'),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildDownloadButton(isDark),
          ] else
            _buildDownloadButton(isDark),
        ],
      ),
    );
  }

  Widget _buildDownloadButton(bool isDark) {
    return GestureDetector(
      onTap: _checkModel,
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        decoration: NeumorphismTheme.neuBox(isDark: isDark, radius: 50),
        child: const Text(
          'بررسی مجدد',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Vazirmatn',
            color: NeumorphismTheme.lightPrimary,
          ),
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