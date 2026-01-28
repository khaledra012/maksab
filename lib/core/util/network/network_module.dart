import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/flavors/flavors_config.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/injection_container.dart';

String baseUrl = FlavorConfig.instance.variables['baseUrl'];

@module
abstract class NetworkModule {
  @lazySingleton
  Dio dio() => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: headers,
      sendTimeout: const Duration(milliseconds: 6000),
      connectTimeout: const Duration(milliseconds: 6000),
      receiveTimeout: const Duration(milliseconds: 6000),
    ),
  );

  @lazySingleton
  ApiBaseHelper apiBaseHelper(Dio dio) => ApiBaseHelper(dio: dio);

  @lazySingleton
  @Named('wafeqDio')
  Dio wafeqDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.wafeq.com/v1/',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        sendTimeout: const Duration(milliseconds: 60000),
        connectTimeout: const Duration(milliseconds: 60000),
        receiveTimeout: const Duration(milliseconds: 60000),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            // Use GetIt to get LoginInfoCubit to avoid circular dependency
            final loginInfoCubit = sl<LoginInfoCubit>();
            final user = loginInfoCubit.user;

            if (user != null && user.isClient) {
              final wafeqAccess = user.clientUser?.access.firstWhere(
                (a) => a.provider.toLowerCase() == 'wafeq',
              );

              if (wafeqAccess != null && wafeqAccess.secret.trim().isNotEmpty) {
                final authHeader = 'Api-Key ${wafeqAccess.secret.trim()}';
                options.headers['Authorization'] = authHeader;
              }
            }
          } catch (e) {
            // Cubit not ready or user not found
          }

          // Locale Handling
          final prefs = await SharedPreferences.getInstance();
          final savedLocale = prefs.getString('locale');
          final locale = savedLocale ?? Intl.defaultLocale ?? 'en';
          options.headers['Accept-Language'] = locale.split('_').first;
          return handler.next(options);
        },
      ),
    );

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
      ),
    );

    return dio;
  }

  @lazySingleton
  @Named('wafeqApi')
  ApiBaseHelper wafeqApiBaseHelper(@Named('wafeqDio') Dio dio) =>
      ApiBaseHelper(dio: dio);
}
