import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import '../core/constants/app_constants.dart';

class GemmaService {
  static bool _isInitialized = false;
  static InferenceModel? _model;

  static Future<bool> isModelDownloaded() async {
    return File(AppConstants.modelPath).existsSync();
  }

  static Future<void> initialize() async {
    if (_isInitialized) return;
    if (!File(AppConstants.modelPath).existsSync()) {
      throw StateError('Model not found at ${AppConstants.modelPath}');
    }
    try {
      await FlutterGemma.installModel(
        modelType: ModelType.gemmaIt,
      ).fromFile(AppConstants.modelPath).install();

      _model = await FlutterGemma.getActiveModel(
        maxTokens: 512,
        preferredBackend: PreferredBackend.gpu,
      );
      _isInitialized = true;
    } catch (e, st) {
      debugPrint('Gemma init error: $e\n$st');
      rethrow;
    }
  }

  static Future<String> _generate(String prompt) async {
    if (!_isInitialized) await initialize();
    try {
      final session = await _model!.createSession(
        temperature: 0.7,
        topK: 40,
        randomSeed: 42,
      );
      await session.addQueryChunk(
        Message.text(text: prompt, isUser: true),
      );
      final response = await session.getResponse();
      await session.close();
      return response ?? 'پاسخی دریافت نشد';
    } catch (e) {
      debugPrint('Gemma generate error: $e');
      return 'خطا: $e';
    }
  }

  static Future<String> generate({
    required String prompt,
    bool isDari = true,
  }) async {
    return _generate(prompt);
  }

  static Future<String> summarize({
    required String text,
    bool isDari = true,
  }) async {
    final prompt = isDari
        ? '${AppConstants.summarizePromptDari}$text'
        : '${AppConstants.summarizePromptEn}$text';
    return _generate(prompt);
  }

  static Future<String> generateQuiz({
    required String text,
    bool isDari = true,
  }) async {
    final prompt = isDari
        ? '${AppConstants.quizPromptDari}$text'
        : '${AppConstants.quizPromptEn}$text';
    return _generate(prompt);
  }

  static void dispose() {
    _model?.close();
    _model = null;
    _isInitialized = false;
  }
}