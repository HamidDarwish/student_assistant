import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/neumorphism.dart';
import '../../core/constants/app_constants.dart';
import '../../services/gemma_service.dart';
import '../model_download/download_screen.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));

    // موقتاً همیشه download screen نشان بده
    // final modelDownloaded = false;
    final modelDownloaded = await GemmaService.isModelDownloaded();

    if (!mounted) return;

    if (modelDownloaded) {
      await GemmaService.initialize();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DownloadScreen()),
      );
    }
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
              )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 500.ms),
            ],
          ),
        ),
      ),
    );
  }
}