import 'package:dio/dio.dart';
import '../storage/secure_prefs.dart';

class DioClient {
  DioClient._();
  static final DioClient instance = DioClient._();

  Dio get dio {
    final d = Dio(
      BaseOptions(
        baseUrl: SecurePrefs.serverUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    d.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.baseUrl = SecurePrefs.serverUrl;
          if (SecurePrefs.token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer ${SecurePrefs.token}';
          }
          handler.next(options);
        },
      ),
    );
    return d;
  }

  static String extractError(Object err) {
    if (err is DioException) {
      final data = err.response?.data;
      if (data is String && data.trim().isNotEmpty) return data.trim().replaceAll('"', '');
      if (data is Map && data['error'] != null) return data['error'].toString();
      return 'تعذر الاتصال بالخادم (${SecurePrefs.serverUrl}). تحقق من الشبكة أو رابط النفق.';
    }
    return err.toString();
  }
}
