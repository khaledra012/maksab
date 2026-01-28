import 'dart:convert';
import 'dart:developer';

import 'package:injectable/injectable.dart';
import 'package:tadween/core/service/cache_service.dart';
import 'package:tadween/features/auth/data/models/login_response.dart';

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
    log("clearing cache");
    await cacheService.clearAll();
  }

  @override
  Future<bool> finishedOnBoarding() async {
    bool finished =
        await cacheService.getValue<bool>(AppKeys.isFinishedOnboarding) ??
        false;
    log("getFinishedOnBoarding: $finished");
    return finished;
  }

  @override
  Future<void> setFinishedOnBoarding(bool finished) async {
    log("setFinishedOnBoarding: $finished");
    await cacheService.setValue(AppKeys.isFinishedOnboarding, finished);
  }

  @override
  Future<User?> getCachedUser() async {
    final raw = await cacheService.getValue<String>(AppKeys.cachedUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
      log("getCachedUser $map");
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
    log("getUserAccessToken $token");
    return token;
  }

  @override
  Future<void> setCachedUser(User? user) async {
    log("setCachedUser ${user?.toRawJson()}");
    if (user == null) {
      await cacheService.remove(AppKeys.cachedUser);
      return;
    }
    await cacheService.setValue<String>(AppKeys.cachedUser, user.toRawJson());
  }

  @override
  Future<void> setUserAccessToken(String? token) async {
    log("setUserAccessToken $token");
    await cacheService.setValue(AppKeys.accessToken, token, secure: true);
  }

  @override
  Future<String?> getUserRefreshToken() async {
    final token = await cacheService.getValue<String>(
      AppKeys.refreshToken,
      secure: true,
    );
    log("getUserRefreshToken $token");
    return token;
  }

  @override
  Future<void> setUserRefreshToken(String? refreshToken) async {
    log("setUserRefreshToken $refreshToken");
    await cacheService.setValue(
      AppKeys.refreshToken,
      refreshToken,
      secure: true,
    );
  }
}
