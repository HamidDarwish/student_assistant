import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/neumorphism.dart';
import '../../core/constants/app_constants.dart';
import '../../services/gemma_service.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasError = false;
  String _statusText = '';

  @override
  void initState() {
    super.initState();
    _checkAndPrepare();
  }

  Future<void> _checkAndPrepare() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    final isReady = await GemmaService.isModelDownloaded();
    if (isReady) {
      _navigate();
      return;
    }

    if (!mounted) return;
    setState(() {
      _hasError = true;
      _statusText =
      'فایل مدل پیدا نشد.\nفایل زیر را در Downloads گوشی بگذار:\n${AppConstants.modelFileName}';
    });
  }

  void _navigate() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: isDark
              ? NeumorphismTheme.darkBackground
              : NeumorphismTheme.lightBackground,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: NeumorphismTheme.neuBox(
                    isDark: isDark,
                    isCircle: true,
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    size: 60,
                    color: NeumorphismTheme.lightPrimary,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .scale(begin: const Offset(0.5, 0.5)),

                const SizedBox(height: 32),

                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Vazirmatn',
                    color: isDark
                        ? NeumorphismTheme.darkText
                        : NeumorphismTheme.lightText,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 300.ms)
                    .slideY(begin: 0.3),

                const SizedBox(height: 8),

                Text(
                  'دستیار درسی هوشمند',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Vazirmatn',
                    color: isDark
                        ? NeumorphismTheme.darkTextSecondary
                        : NeumorphismTheme.lightTextSecondary,
                  ),
                ).animate().fadeIn(duration: 600.ms, delay: 500.ms),

                const SizedBox(height: 48),

                if (!_hasError)
                  CircularProgressIndicator(
                    color: NeumorphismTheme.lightPrimary,
                    strokeWidth: 3,
                  ).animate().fadeIn(duration: 400.ms, delay: 700.ms),

                if (_hasError) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: NeumorphismTheme.neuInner(isDark: isDark),
                    child: Text(
                      _statusText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontFamily: 'Vazirmatn',
                        color: Colors.red,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _hasError = false;
                        _statusText = '';
                      });
                      _checkAndPrepare();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      decoration:
                      NeumorphismTheme.neuBox(isDark: isDark, radius: 16),
                      child: const Text(
                        'دوباره امتحان کن',
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          color: NeumorphismTheme.lightPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}