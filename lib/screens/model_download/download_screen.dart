import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/neumorphism.dart';
import '../../core/constants/app_constants.dart';
import '../../services/model_download_service.dart';
import '../../services/gemma_service.dart';
import '../home/home_screen.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key});

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  double _progress = 0.0;
  String? _error;
  bool _isDownloading = false;
  String? _hfToken;

  void _startDownload([String? token]) {
    setState(() {
      _progress = 0.0;
      _error = null;
      _isDownloading = true;
      if (token != null) _hfToken = token;
    });

    ModelDownloadService.downloadModel(
      hfToken: _hfToken,
      onProgress: (p) {
        setState(() => _progress = p);
      },
      onComplete: () async {
        // Initialize Gemma and navigate to home
        try {
          await GemmaService.initialize();
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } catch (e) {
          setState(() {
            _error = 'خطا در راه‌اندازی مدل بعد از دانلود: $e';
            _isDownloading = false;
          });
        }
      },
      onError: (err) async {
        // If the server returned 401, prompt user for a Hugging Face token and retry
        if (err.contains('401') || err.toLowerCase().contains('unauthorized') || err.contains('توکن')) {
          setState(() => _isDownloading = false);
          final token = await _promptForToken();
          if (token != null && token.isNotEmpty) {
            _startDownload(token);
            return;
          }
        }

        setState(() {
          _error = err;
          _isDownloading = false;
        });
      },
    );
  }

  Future<String?> _promptForToken() async {
    final controller = TextEditingController();
    return showDialog<String?>(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          title: const Text('Hugging Face Token'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('برای دانلود مدل این فایل نیاز به توکن Hugging Face دارد. توکن را وارد کنید:'),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                decoration: const InputDecoration(hintText: 'hf_xxx...'),
                obscureText: true,
                style: TextStyle(color: isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('لغو')),
            TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('تایید')),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? NeumorphismTheme.darkBackground
        : NeumorphismTheme.lightBackground;
    final textColor = isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText;
    final subColor = isDark ? NeumorphismTheme.darkTextSecondary : NeumorphismTheme.lightTextSecondary;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: NeumorphismTheme.neuBox(isDark: isDark, isCircle: true),
                  child: Icon(
                    Icons.download_rounded,
                    size: 56,
                    color: NeumorphismTheme.lightPrimary,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .scale(begin: const Offset(0.6, 0.6)),
                const SizedBox(height: 24),
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Vazirmatn',
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'برای استفاده از امکانات AI، مدل را یک‌بار دانلود کنید (${AppConstants.modelSizeMB}MB)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    color: subColor,
                  ),
                ),
                const SizedBox(height: 24),

                if (_isDownloading) ...[
                  CircularPercentIndicator(
                    radius: 72,
                    lineWidth: 8,
                    percent: _progress.clamp(0.0, 1.0),
                    center: Text(
                      '${(_progress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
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
                  const SizedBox(height: 24),
                  Text(
                    'در حال دانلود...',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      color: subColor,
                    ),
                  ),
                ] else if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: NeumorphismTheme.neuInner(isDark: isDark),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontFamily: 'Vazirmatn',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildButton(
                    label: 'دوباره امتحان کن',
                    isDark: isDark,
                    onTap: _startDownload,
                  ),
                ] else
                  _buildButton(
                    label: 'شروع دانلود',
                    isDark: isDark,
                    onTap: _startDownload,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
        decoration: NeumorphismTheme.neuBox(isDark: isDark, radius: 50),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Vazirmatn',
            color: NeumorphismTheme.lightPrimary,
          ),
        ),
      ),
    );
  }
}