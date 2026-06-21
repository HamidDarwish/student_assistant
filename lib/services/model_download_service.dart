import 'dart:io';
import '../core/constants/app_constants.dart';

class ModelDownloadService {
  static Future<void> downloadModel({
    required Function(double progress) onProgress,
    required Function() onComplete,
    required Function(String error) onError,
  }) async {
    final exists = File(AppConstants.modelPath).existsSync();
    if (exists) {
      onProgress(1.0);
      onComplete();
    } else {
      onError('فایل مدل پیدا نشد.\nفایل را در Downloads گوشی بگذار:\n${AppConstants.modelFileName}');
    }
  }

  static void cancelDownload() {}

  static Future<void> deleteModel() async {
    final file = File(AppConstants.modelPath);
    if (await file.exists()) await file.delete();
  }
}