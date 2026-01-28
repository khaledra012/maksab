import 'package:dio/dio.dart';

class SecretKeyInterceptor extends Interceptor {
  static const String _secretKey =
      '35dda1a706933a28d09b021322e0339a.E8E6QS1/ftmYaO3I8HcZFzLYH+76hH0xBa+mLaKJxzo=';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['x-secret-key'] = _secretKey;
    super.onRequest(options, handler);
  }
}
