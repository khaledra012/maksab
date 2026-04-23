import 'dart:async';
import 'package:dio/dio.dart';
import 'package:maksab/core/flavors/flavors_config.dart';
import 'package:maksab/core/service/cache_service.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/auth/presentation/pages/login_screen.dart';
import 'package:maksab/injection_container.dart';

class TokenInterceptor extends Interceptor {
  final Dio refreshDio = Dio();

  bool _isRefreshing = false;
  final List<Function(String token)> _retryQueue = [];

  TokenInterceptor() {
    refreshDio.interceptors.clear();
    refreshDio.options = BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    );
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await cacheService.getValue<String>(
      AppKeys.accessToken,
      secure: true,
    );

    if (token != null && token.isNotEmpty) {
      options.headers['X-T'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // If not 401 → normal
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final RequestOptions requestOptions = err.requestOptions;

    // first request that hits 401
    if (!_isRefreshing) {
      _isRefreshing = true;

      final newToken = await _refreshToken();
      _isRefreshing = false;

      if (newToken != null) {
        // run queued requests
        for (var callback in _retryQueue) {
          callback(newToken);
        }
        _retryQueue.clear();

        // retry original request
        requestOptions.headers['X-T'] = 'Bearer $newToken';
        return handler.resolve(await sl<Dio>().fetch(requestOptions));
      }

      // refresh failed → logout user
      _retryQueue.clear();
      await _logoutUser();

      return handler.reject(err);
    }

    // if refresh is already running → queue request
    final completer = Completer<Response>();

    _retryQueue.add((String token) async {
      requestOptions.headers['X-T'] = 'Bearer $token';

      try {
        final response = await sl<Dio>().fetch(requestOptions);
        if (!completer.isCompleted) completer.complete(response);
      } catch (e) {
        if (!completer.isCompleted) completer.completeError(e);
      }
    });

    return handler.resolve(await completer.future);
  }

  Future<String?> _refreshToken() async {
    try {
      final refresh = await cacheService.getValue<String>(
        AppKeys.refreshToken,
        secure: true,
      );

      if (refresh == null) return null;

      final loginInfoCubit = sl<LoginInfoCubit>();
      final isEmployee = loginInfoCubit.isEmployee;

      final endpoint = isEmployee ? 'auth/refresh' : 'client/refresh';
      final tokenKey = isEmployee ? 'UserAccessToken' : 'CustomerAccessToken';

      final response = await refreshDio.patch(
        '${FlavorConfig.instance.variables['baseUrl']}$endpoint',
        data: {'Token': refresh},
        options: Options(validateStatus: (_) => true),
      );
      if (response.statusCode == 401 || response.statusCode == 403) {
        return null;
      }
      if (response.statusCode == 200) {
        final newToken = response.data['data'][tokenKey];
        await cacheService.setValue(
          AppKeys.accessToken,
          newToken,
          secure: true,
        );
        return newToken;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _logoutUser() async {
    await cacheService.clearAll();
    Future.microtask(() {
      appNavigator.popUtill(screen: const LoginScreen());
    });
  }
}
