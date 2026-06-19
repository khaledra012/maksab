import 'package:dartz/dartz.dart';
import 'package:firebase_notifications_handler/firebase_notifications_handler.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/util/network/data_source_result.dart';
import 'package:maksab/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:maksab/features/auth/data/models/change_password_response.dart';
import 'package:maksab/features/auth/data/models/device_token_response.dart';
// import 'package:maksab/features/auth/data/models/device_token_response.dart'; // Removed as class is now in this file as DeviceTokenParams or Unit used
import 'package:maksab/features/auth/data/models/login_response.dart';
import 'package:maksab/features/auth/domain/params/change_password_params.dart';
import 'package:maksab/features/auth/domain/params/login_params.dart';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract class AuthRepository {
  Future<Either<Failure, LoginResponse>> clientLogin(LoginParams params);
  Future<Either<Failure, LoginResponse>> employeeLogin(LoginParams params);
  Future<Either<Failure, Unit>> registerDeviceToken({
    required String ownerId,
    required String ownerType,
  });
  Future<Either<Failure, ChangePasswordResponse>> changePassword(
    ChangePasswordParams params,
  );
  Future<Either<Failure, Unit>> logout(String refreshToken);
}

@LazySingleton(as: AuthRepository)
class AuthRepoImpl implements AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;
  AuthRepoImpl(this.authRemoteDataSource);

  @override
  Future<Either<Failure, LoginResponse>> clientLogin(LoginParams params) async {
    return authRemoteDataSource
        .clientLogin(params: params)
        .mapError((json) => LoginResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, LoginResponse>> employeeLogin(
    LoginParams params,
  ) async {
    return authRemoteDataSource
        .employeeLogin(params: params)
        .mapError((json) => LoginResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, ChangePasswordResponse>> changePassword(
    ChangePasswordParams params,
  ) async {
    return authRemoteDataSource
        .changePassword(params)
        .mapError((json) => ChangePasswordResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, Unit>> logout(String refreshToken) async {
    return authRemoteDataSource.logout(refreshToken).mapError((_) => unit);
  }

  Future<void> _waitForFcmToken({int maxRetries = 20}) async {
    int retries = 0;
    while ((FirebaseNotificationsHandler.fcmToken?.isEmpty ?? true) &&
        retries < maxRetries) {
      await Future.delayed(const Duration(milliseconds: 200));
      retries++;
    }
  }

  Future<DeviceTokenParams> _getDeviceTokenData({
    required String ownerType,
    required String? ownerId,
  }) async {
    await _waitForFcmToken();
    final deviceInfo = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();
    String? deviceModel;
    String? deviceName;
    String? deviceOsVersion;
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceModel = androidInfo.model;
      deviceName = androidInfo.brand;
      deviceOsVersion = androidInfo.version.release;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceModel = iosInfo.name;
      deviceName = iosInfo.systemName;
      deviceOsVersion = iosInfo.systemVersion;
    }
    return DeviceTokenParams(
      deviceToken: FirebaseNotificationsHandler.fcmToken ?? "",
      devicePlatform: Platform.isAndroid ? "android" : "ios",
      deviceOwnerType: ownerType,
      deviceOwnerId: ownerId,
      deviceAppVersion: packageInfo.version,
      deviceOsVersion: deviceOsVersion,
      deviceLocale: Platform.localeName,
      deviceModel: deviceModel,
      deviceName: deviceName,
    );
  }

  @override
  Future<Either<Failure, Unit>> registerDeviceToken({
    required String ownerId,
    required String ownerType,
  }) async {
    final params = await _getDeviceTokenData(
      ownerType: ownerType,
      ownerId: ownerId,
    );
    
    // Add debug logging to track token registration
    final result = await authRemoteDataSource.getFcmToken(params).mapError((json) => unit);
    result.fold(
      (failure) => print("❌ FCM Token registration failed: ${failure.message}"),
      (response) => print("✅ FCM Token registered successfully on backend: ${params.deviceToken}"),
    );
    
    return result;
  }
}
