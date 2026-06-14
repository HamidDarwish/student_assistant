import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../core/constants/app_constants.dart';

class ModelDownloadService {
  static final Dio _dio = Dio();
  static CancelToken? _cancelToken;

  static Future<String> get _savePath async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/${AppConstants.modelFileName}';
  }

  static Future<void> downloadModel({
    required Function(double progress) onProgress,
    required Function() onComplete,
    required Function(String error) onError,
  }) async {
    try {
      final savePath = await _savePath;
      _cancelToken = CancelToken();

      await _dio.download(
        AppConstants.modelDownloadUrl,
        savePath,
        cancelToken: _cancelToken,
        options: Options(
          followRedirects: true,
          maxRedirects: 5,
          receiveTimeout: const Duration(minutes: 60),
          headers: {
            'Authorization': 'Bearer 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', // token جدید
          },
        ),
        onReceiveProgress: (received, total) {
          if (total != -1) {
            onProgress(received / total);
          }
        },
      );

      // چک کن فایل درست است
      final file = File(savePath);
      final fileSize = await file.length();

      if (fileSize < 1000000) {
        await file.delete();
        onError('فایل خراب است. دوباره امتحان کن.');
        return;
      }

      onComplete();
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        onError('دانلود لغو شد');
      } else {
        onError('خطا در دانلود: ${e.message}');
      }
    } catch (e) {
      onError('خطای ناشناخته: $e');
    }
  }

  static void cancelDownload() {
    _cancelToken?.cancel();
  }

  static Future<void> deleteModel() async {
    final path = await _savePath;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}