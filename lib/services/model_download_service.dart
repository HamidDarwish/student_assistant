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
    String? hfToken,
  }) async {
    try {
      final savePath = await _savePath;
      _cancelToken = CancelToken();

      final options = Options(
        receiveTimeout: const Duration(minutes: 30),
        headers: hfToken != null ? {'Authorization': 'Bearer $hfToken'} : null,
      );

      await _dio.download(
        AppConstants.modelDownloadUrl,
        savePath,
        cancelToken: _cancelToken,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            onProgress(progress);
          }
        },
        options: options,
      );

      onComplete();
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        onError('دانلود لغو شد');
      } else {
        final status = e.response?.statusCode;
        if (status == 401) {
          onError('401 Unauthorized: توکن Hugging Face لازم است');
        } else {
          onError('خطا در دانلود: ${e.message}');
        }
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