import 'package:injectable/injectable.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/auth/data/models/device_token_response.dart';
import 'package:tadween/features/auth/domain/params/change_password_params.dart';
import 'package:tadween/features/auth/domain/params/login_params.dart';

abstract class AuthRemoteDataSource {
  DatasourceResult clientLogin({required LoginParams params});
  DatasourceResult employeeLogin({required LoginParams params});
  DatasourceResult changePassword(ChangePasswordParams params);
  DatasourceResult logout(String refreshToken);
  DatasourceResult getFcmToken(DeviceTokenParams params);
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiBaseHelper apiBaseHelper;

  AuthRemoteDataSourceImpl(this.apiBaseHelper);
  @override
  DatasourceResult clientLogin({required LoginParams params}) async {
    return await apiBaseHelper.patch(
      url: 'client/login',
      body: {...params.toJson()},
    );
  }

  @override
  DatasourceResult employeeLogin({required LoginParams params}) async {
    return await apiBaseHelper.patch(url: 'auth', body: {...params.toJson()});
  }

  @override
  DatasourceResult changePassword(ChangePasswordParams params) async {
    return await apiBaseHelper.put(url: 'client', body: params.toJson());
  }

  @override
  DatasourceResult logout(String refreshToken) async {
    return await apiBaseHelper.post(
      url: 'client/logout',
      body: {'Token': refreshToken},
    );
  }

  @override
  DatasourceResult getFcmToken(DeviceTokenParams params) {
    return apiBaseHelper.post(url: 'notify/device', body: params.toJson());
  }
}
