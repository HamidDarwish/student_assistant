import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/neumorphism.dart';
import '../../core/constants/app_constants.dart';
import '../../services/gemma_service.dart';
import '../../services/model_download_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDark = false;
  bool _modelExists = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _checkModel();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDark = prefs.getBool(AppConstants.keyThemeMode) ?? false;
    });
  }

  Future<void> _checkModel() async {
    final exists = await GemmaService.isModelDownloaded();
    setState(() => _modelExists = exists);
  }

  Future<void> _deleteModel() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف مدل',
            style: TextStyle(fontFamily: 'Vazirmatn')),
        content: const Text(
          'آیا مطمئن هستید؟ باید دوباره دانلود کنید.',
          style: TextStyle(fontFamily: 'Vazirmatn'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو',
                style: TextStyle(fontFamily: 'Vazirmatn')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف',
                style: TextStyle(
                    color: Colors.red, fontFamily: 'Vazirmatn')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ModelDownloadService.deleteModel();
      GemmaService.dispose();
      setState(() => _modelExists = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('مدل حذف شد',
                style: TextStyle(fontFamily: 'Vazirmatn')),
          ),
        );
      }
    }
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
        title: const Text('تنظیمات',
            style: TextStyle(fontFamily: 'Vazirmatn')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ظاهر
            _sectionTitle('ظاهر', textColor),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: NeumorphismTheme.neuBox(isDark: isDark),
              child: Row(
                children: [
                  const Icon(Icons.dark_mode_rounded,
                      color: NeumorphismTheme.lightPrimary, size: 22),
                  const SizedBox(width: 12),
                  Text('حالت تاریک',
                      style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          color: textColor,
                          fontSize: 15)),
                  const Spacer(),
                  Switch(
                    value: _isDark,
                    activeColor: NeumorphismTheme.lightPrimary,
                    onChanged: (val) async {
                      setState(() => _isDark = val);
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool(AppConstants.keyThemeMode, val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // مدل AI
            _sectionTitle('مدل AI', textColor),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: NeumorphismTheme.neuBox(isDark: isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.memory_rounded,
                          color: NeumorphismTheme.lightPrimary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Gemma 3 270M',
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _modelExists
                              ? Colors.green.withOpacity(0.2)
                              : Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _modelExists ? 'نصب شده ✅' : 'نصب نشده ❌',
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 12,
                            color: _modelExists
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'حجم: ${AppConstants.modelSizeMB}MB | کاملاً آفلاین',
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 12,
                      color: subColor,
                    ),
                  ),
                  if (_modelExists) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _deleteModel,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 16),
                        decoration: NeumorphismTheme.neuInner(
                            isDark: isDark, radius: 10),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.delete_outline_rounded,
                                color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'حذف مدل',
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                color: Colors.red,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // درباره
            _sectionTitle('درباره', textColor),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: NeumorphismTheme.neuBox(isDark: isDark),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: NeumorphismTheme.lightPrimary, size: 20),
                      const SizedBox(width: 8),
                      Text('نسخه برنامه',
                          style: TextStyle(
                              fontFamily: 'Vazirmatn', color: textColor)),
                      const Spacer(),
                      Text(AppConstants.appVersion,
                          style: TextStyle(
                              fontFamily: 'Vazirmatn', color: subColor)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.school_rounded,
                          color: NeumorphismTheme.lightPrimary, size: 20),
                      const SizedBox(width: 8),
                      Text('ساخته شده توسط PixelPy',
                          style: TextStyle(
                              fontFamily: 'Vazirmatn', color: textColor)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        fontFamily: 'Vazirmatn',
        color: textColor.withOpacity(0.5),
      ),
    );
  }
}