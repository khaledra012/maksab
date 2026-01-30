import 'package:dio/dio.dart';

class SecretKeyInterceptor extends Interceptor {
  static const String _secretKey =
      '1d8b1151cc306119bcd3293c5a3787b2.ziXLwAqwN85FIERbYciIRgtYccb6z9iPJ3RZX0eKIwE=';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['x-secret-key'] = _secretKey;
    super.onRequest(options, handler);
  }
}
