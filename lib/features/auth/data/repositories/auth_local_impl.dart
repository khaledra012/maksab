import 'package:injectable/injectable.dart';
import 'package:tadween/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:tadween/features/auth/data/models/login_response.dart';

abstract class LocalRepository {
  Future<String?> getUserAccessToken();
  Future<void> setUserAccessToken(String? token);
  Future<String?> getUserRefreshToken();
  Future<void> setUserRefreshToken(String? refreshToken);
  Future<void> setCachedUser(User? user);
  Future<User?> getCachedUser();
  Future<void> setFinishedOnBoarding(bool finishedOnboarding);
  Future<bool> finishedOnBoarding();
}

@Injectable(as: LocalRepository)
class LocalRepositoryImpl extends LocalRepository {
  final AuthLocalDataSource dataSource;

  LocalRepositoryImpl({required this.dataSource});

  @override
  Future<bool> finishedOnBoarding() => dataSource.finishedOnBoarding();

  @override
  Future<String?> getUserAccessToken() => dataSource.getUserAccessToken();

  @override
  Future<void> setUserAccessToken(String? token) =>
      dataSource.setUserAccessToken(token);

  @override
  Future<User?> getCachedUser() => dataSource.getCachedUser();

  @override
  Future<void> setCachedUser(User? user) => dataSource.setCachedUser(user);

  @override
  Future<void> setFinishedOnBoarding(bool finishedOnboarding) =>
      dataSource.setFinishedOnBoarding(finishedOnboarding);

  @override
  Future<String?> getUserRefreshToken() => dataSource.getUserRefreshToken();

  @override
  Future<void> setUserRefreshToken(String? refreshToken) =>
      dataSource.setUserRefreshToken(refreshToken);
}
