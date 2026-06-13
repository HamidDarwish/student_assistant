import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:path_provider/path_provider.dart';
import '../core/constants/app_constants.dart';

class GemmaService {
  static bool _isInitialized = false;

  static Future<String> get modelPath async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/${AppConstants.modelFileName}';
  }

  static Future<bool> isModelDownloaded() async {
    final path = await modelPath;
    final file = File(path);
    return await file.exists();
  }

  static Future<void> initialize() async {
    if (_isInitialized) return;
    final path = await modelPath;
    final file = File(path);
    if (!await file.exists()) {
      throw StateError('Model file not found at $path. Please download the model first.');
    }

    try {
      await FlutterGemmaPlugin.instance.init(
        modelPath: path,
        maxTokens: 512,
        temperature: 0.7,
        topK: 40,
      );
      _isInitialized = true;
    } catch (e, st) {
      debugPrint('Gemma initialize failed: $e\n$st');
      rethrow;
    }
  }

  static Future<String> generate({
    required String prompt,
    bool isDari = true,
  }) async {
    if (!_isInitialized) await initialize();

    final systemPrompt = isDari ? AppConstants.systemPromptDari : AppConstants.systemPromptEn;
    final fullPrompt = '$systemPrompt\n\nکاربر: $prompt\n\nپاسخ:';

    try {
      final response = await FlutterGemmaPlugin.instance.getResponse(prompt: fullPrompt);
      return response ?? 'خطا در دریافت پاسخ';
    } catch (e, st) {
      debugPrint('Gemma generate error: $e\n$st');
      return 'خطا در دریافت پاسخ';
    }
  }

  static Future<String> summarize({
    required String text,
    bool isDari = true,
  }) async {
    if (!_isInitialized) await initialize();

    final prompt = isDari ? '${AppConstants.summarizePromptDari}$text' : '${AppConstants.summarizePromptEn}$text';

    try {
      final response = await FlutterGemmaPlugin.instance.getResponse(prompt: prompt);
      return response ?? 'خطا در خلاصه‌سازی';
    } catch (e, st) {
      debugPrint('Gemma summarize error: $e\n$st');
      return 'خطا در خلاصه‌سازی';
    }
  }

  static Future<String> generateQuiz({
    required String text,
    bool isDari = true,
  }) async {
    if (!_isInitialized) await initialize();

    final prompt = isDari ? '${AppConstants.quizPromptDari}$text' : '${AppConstants.quizPromptEn}$text';

    try {
      final response = await FlutterGemmaPlugin.instance.getResponse(prompt: prompt);
      return response ?? '[]';
    } catch (e, st) {
      debugPrint('Gemma generateQuiz error: $e\n$st');
      return '[]';
    }
  }

  static void dispose() {
    // The underlying plugin does not expose a public dispose method in all
    // versions — just mark GemmaService as uninitialized so it can be
    // re-initialized if needed.
    _isInitialized = false;
  }
}