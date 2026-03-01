import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:maksab/core/service/cache_service.dart';
import 'package:maksab/features/auth/data/models/login_response.dart';

abstract class AuthLocalDataSource {
  Future<void> setUserAccessToken(String? token);
  Future<String?> getUserAccessToken();

  Future<void> setUserRefreshToken(String? refreshToken);
  Future<String?> getUserRefreshToken();

  Future<void> setCachedUser(User? user);
  Future<User?> getCachedUser();

  Future<void> setFinishedOnBoarding(bool finished);
  Future<bool> finishedOnBoarding();

  Future<void> clearCache();
}

@Injectable(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl extends AuthLocalDataSource {
  final CacheService cacheService;
  AuthLocalDataSourceImpl({required this.cacheService});

  @override
  Future<void> clearCache() async {
    await cacheService.clearAll();
  }

  @override
  Future<bool> finishedOnBoarding() async {
    bool finished =
        await cacheService.getValue<bool>(AppKeys.isFinishedOnboarding) ??
        false;
    return finished;
  }

  @override
  Future<void> setFinishedOnBoarding(bool finished) async {
    await cacheService.setValue(AppKeys.isFinishedOnboarding, finished);
  }

  @override
  Future<User?> getCachedUser() async {
    final raw = await cacheService.getValue<String>(
      AppKeys.cachedUser,
      secure: true,
    );
    if (raw == null || raw.isEmpty) return null;
    try {
      final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
      return User.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> getUserAccessToken() async {
    final token = await cacheService.getValue<String>(
      AppKeys.accessToken,
      secure: true,
    );
    return token;
  }

  @override
  Future<void> setCachedUser(User? user) async {
    if (user == null) {
      await cacheService.remove(AppKeys.cachedUser, secure: true);
      return;
    }
    await cacheService.setValue<String>(
      AppKeys.cachedUser,
      user.toRawJson(),
      secure: true,
    );
  }

  @override
  Future<void> setUserAccessToken(String? token) async {
    await cacheService.setValue(AppKeys.accessToken, token, secure: true);
  }

  @override
  Future<String?> getUserRefreshToken() async {
    final token = await cacheService.getValue<String>(
      AppKeys.refreshToken,
      secure: true,
    );
    return token;
  }

  @override
  Future<void> setUserRefreshToken(String? refreshToken) async {
    await cacheService.setValue(
      AppKeys.refreshToken,
      refreshToken,
      secure: true,
    );
  }
}
