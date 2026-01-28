// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import 'core/constant/styles/theme/theme_cubit.dart' as _i38;
import 'core/service/cache_service.dart' as _i251;
import 'core/service/socket_service.dart' as _i563;
import 'core/util/navigator.dart' as _i109;
import 'core/util/network/api_base_helper.dart' as _i755;
import 'core/util/network/network_module.dart' as _i1063;
import 'features/auth/data/datasources/auth_local_data_source.dart' as _i791;
import 'features/auth/data/datasources/auth_remote_data_source.dart' as _i767;
import 'features/auth/data/repositories/auth_local_impl.dart' as _i190;
import 'features/auth/data/repositories/auth_repo_impl.dart' as _i426;
import 'features/auth/domain/usecases/getters/get_cached_user_use_case.dart'
    as _i407;
import 'features/auth/domain/usecases/getters/get_is_onboarding_finished_usecase.dart'
    as _i339;
import 'features/auth/domain/usecases/getters/get_user_refresh_token_usecase.dart'
    as _i285;
import 'features/auth/domain/usecases/getters/get_user_token_usecase.dart'
    as _i8;
import 'features/auth/domain/usecases/setters/set_cached_user_usecase.dart'
    as _i697;
import 'features/auth/domain/usecases/setters/set_is_onboarding_finished_usecase.dart'
    as _i975;
import 'features/auth/domain/usecases/setters/set_user_refresh_token_usecase.dart'
    as _i337;
import 'features/auth/domain/usecases/setters/set_user_token_usecase.dart'
    as _i921;
import 'features/auth/presentation/cubit/change_password/change_password_cubit.dart'
    as _i978;
import 'features/auth/presentation/cubit/login/login_cubit.dart' as _i915;
import 'features/auth/presentation/cubit/login_info/login_info_cubit.dart'
    as _i603;
import 'features/auth/presentation/cubit/logout/logout_cubit.dart' as _i976;
import 'features/billing/data/datasources/billing_remote_data_source.dart'
    as _i1023;
import 'features/billing/data/repositories/billing_repository.dart' as _i648;
import 'features/billing/presentation/cubit/billing_history/billing_history_cubit.dart'
    as _i892;
import 'features/billing/presentation/cubit/get_files/get_files_cubit.dart'
    as _i362;
import 'features/billing/presentation/cubit/read_file/read_file_cubit.dart'
    as _i566;
import 'features/chat/data/datasources/chat_members_remote_data_source.dart'
    as _i1002;
import 'features/chat/data/repositories/chat_members_repository.dart' as _i209;
import 'features/chat/domain/usecases/get_customers_usecase.dart' as _i872;
import 'features/chat/domain/usecases/get_employees_usecase.dart' as _i932;
import 'features/chat/presentation/cubit/chat_cubit.dart' as _i794;
import 'features/document/data/datasources/document_remote_data_source.dart'
    as _i1011;
import 'features/document/data/repositories/document_repository.dart' as _i666;
import 'features/document/presentation/cubit/document_cubit.dart' as _i551;
import 'features/document/presentation/services/chunked_upload_service.dart'
    as _i53;
import 'features/home/data/datasources/home_remote_data_source.dart' as _i359;
import 'features/home/data/repositories/home_repository.dart' as _i253;
import 'features/home/presentation/cubit/bottom_nav_cubit.dart' as _i924;
import 'features/home/presentation/cubit/home_cubit.dart' as _i403;
import 'features/home/presentation/cubit/home_data/home_cubit.dart' as _i259;
import 'features/home/presentation/cubit/renewal_request/renewal_request_cubit.dart'
    as _i48;
import 'features/included_service/data/datasources/included_service_data_source.dart'
    as _i845;
import 'features/included_service/data/repositories/included_service_repository.dart'
    as _i793;
import 'features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart'
    as _i94;
import 'features/reports/data/datasources/reports_remote_datasource.dart'
    as _i785;
import 'features/reports/data/repositories/reports_repositiories.dart' as _i627;
import 'features/reports/data/services/analysis_service.dart' as _i577;
import 'features/reports/presentation/cubit/reports_cubit.dart' as _i226;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    final networkModule = _$NetworkModule();
    gh.factory<_i53.ChunkedUploadService>(() => _i53.ChunkedUploadService());
    await gh.lazySingletonAsync<_i251.CacheService>(
      () => registerModule.cacheService,
      preResolve: true,
    );
    gh.lazySingleton<_i109.AppNavigator>(() => _i109.AppNavigator());
    gh.lazySingleton<_i361.Dio>(() => networkModule.dio());
    gh.lazySingleton<_i924.BottomNavCubit>(() => _i924.BottomNavCubit());
    gh.lazySingleton<_i577.AnalysisService>(() => _i577.AnalysisService());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.wafeqDio(),
      instanceName: 'wafeqDio',
    );
    gh.lazySingleton<_i755.ApiBaseHelper>(
      () => networkModule.wafeqApiBaseHelper(
        gh<_i361.Dio>(instanceName: 'wafeqDio'),
      ),
      instanceName: 'wafeqApi',
    );
    gh.lazySingleton<_i755.ApiBaseHelper>(
      () => networkModule.apiBaseHelper(gh<_i361.Dio>()),
    );
    gh.factory<_i791.AuthLocalDataSource>(
      () =>
          _i791.AuthLocalDataSourceImpl(cacheService: gh<_i251.CacheService>()),
    );
    gh.lazySingleton<_i359.HomeRemoteDataSource>(
      () => _i359.HomeRemoteDataSourceImpl(gh<_i755.ApiBaseHelper>()),
    );
    gh.factory<_i190.LocalRepository>(
      () => _i190.LocalRepositoryImpl(
        dataSource: gh<_i791.AuthLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i1023.BillingRemoteDataSource>(
      () => _i1023.BillingRemoteDataSourceImpl(gh<_i755.ApiBaseHelper>()),
    );
    gh.lazySingleton<_i767.AuthRemoteDataSource>(
      () => _i767.AuthRemoteDataSourceImpl(gh<_i755.ApiBaseHelper>()),
    );
    gh.lazySingleton<_i38.ThemeCubit>(
      () => _i38.ThemeCubit(cacheService: gh<_i251.CacheService>()),
    );
    gh.lazySingleton<_i1011.DocumentRemoteDataSource>(
      () => _i1011.DocumentRemoteDataSourceImpl(gh<_i755.ApiBaseHelper>()),
    );
    gh.factory<_i407.GetCachedUserUseCase>(
      () => _i407.GetCachedUserUseCase(gh<_i190.LocalRepository>()),
    );
    gh.factory<_i339.GetIsOnboardingFinishedUseCase>(
      () => _i339.GetIsOnboardingFinishedUseCase(gh<_i190.LocalRepository>()),
    );
    gh.factory<_i285.GetUserRefreshTokenUsecase>(
      () => _i285.GetUserRefreshTokenUsecase(gh<_i190.LocalRepository>()),
    );
    gh.factory<_i8.GetUserTokenUseCase>(
      () => _i8.GetUserTokenUseCase(gh<_i190.LocalRepository>()),
    );
    gh.factory<_i697.SetCachedUserUseCase>(
      () => _i697.SetCachedUserUseCase(gh<_i190.LocalRepository>()),
    );
    gh.factory<_i975.SetIsOnboardingFinishedUseCase>(
      () => _i975.SetIsOnboardingFinishedUseCase(gh<_i190.LocalRepository>()),
    );
    gh.factory<_i337.SetUserRefreshTokenUsecase>(
      () => _i337.SetUserRefreshTokenUsecase(gh<_i190.LocalRepository>()),
    );
    gh.factory<_i921.SetUserTokenUseCase>(
      () => _i921.SetUserTokenUseCase(gh<_i190.LocalRepository>()),
    );
    gh.singleton<_i603.LoginInfoCubit>(
      () => _i603.LoginInfoCubit(
        gh<_i339.GetIsOnboardingFinishedUseCase>(),
        gh<_i975.SetIsOnboardingFinishedUseCase>(),
        gh<_i8.GetUserTokenUseCase>(),
        gh<_i407.GetCachedUserUseCase>(),
        gh<_i921.SetUserTokenUseCase>(),
        gh<_i697.SetCachedUserUseCase>(),
      ),
    );
    gh.lazySingleton<_i563.SocketService>(
      () => _i563.SocketService(gh<_i8.GetUserTokenUseCase>()),
    );
    gh.lazySingleton<_i785.ReportsRemoteDatasource>(
      () => _i785.ReportsRemoteDatasourceImpl(
        gh<_i755.ApiBaseHelper>(),
        wafeqApi: gh<_i755.ApiBaseHelper>(instanceName: 'wafeqApi'),
      ),
    );
    gh.lazySingleton<_i426.AuthRepository>(
      () => _i426.AuthRepoImpl(gh<_i767.AuthRemoteDataSource>()),
    );
    gh.lazySingleton<_i666.DocumentRepository>(
      () => _i666.DocumentRepositoryImpl(
        documentRemoteDataSource: gh<_i1011.DocumentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i794.ChatCubit>(
      () => _i794.ChatCubit(
        socketService: gh<_i563.SocketService>(),
        documentRepository: gh<_i666.DocumentRepository>(),
      ),
    );
    gh.lazySingleton<_i253.HomeRepository>(
      () => _i253.HomeRepositoryImpl(gh<_i359.HomeRemoteDataSource>()),
    );
    gh.lazySingleton<_i627.ReportsRepository>(
      () => _i627.ReportsRepositoryImpl(
        remoteDataSource: gh<_i785.ReportsRemoteDatasource>(),
      ),
    );
    gh.factory<_i551.DocumentCubit>(
      () => _i551.DocumentCubit(
        repository: gh<_i666.DocumentRepository>(),
        uploadService: gh<_i53.ChunkedUploadService>(),
      ),
    );
    gh.factory<_i978.ChangePasswordCubit>(
      () =>
          _i978.ChangePasswordCubit(authRepository: gh<_i426.AuthRepository>()),
    );
    gh.factory<_i976.LogoutCubit>(
      () => _i976.LogoutCubit(authRepository: gh<_i426.AuthRepository>()),
    );
    gh.factory<_i915.LoginCubit>(
      () => _i915.LoginCubit(
        authRepository: gh<_i426.AuthRepository>(),
        setUserTokenUseCase: gh<_i921.SetUserTokenUseCase>(),
        setCachedUserUseCase: gh<_i697.SetCachedUserUseCase>(),
        setUserRefreshTokenUsecase: gh<_i337.SetUserRefreshTokenUsecase>(),
        getUserRefreshTokenUsecase: gh<_i285.GetUserRefreshTokenUsecase>(),
      ),
    );
    gh.lazySingleton<_i1002.ChatMembersRemoteDataSource>(
      () => _i1002.ChatMembersRemoteDataSourceImpl(gh<_i755.ApiBaseHelper>()),
    );
    gh.factory<_i403.HomeCubit>(
      () => _i403.HomeCubit(gh<_i253.HomeRepository>()),
    );
    gh.lazySingleton<_i648.BillingRepository>(
      () => _i648.BillingRepositoryImpl(gh<_i1023.BillingRemoteDataSource>()),
    );
    gh.lazySingleton<_i845.IncludedServiceDataSource>(
      () => _i845.IncludedServiceDataSourceImpl(gh<_i755.ApiBaseHelper>()),
    );
    gh.factory<_i566.ReadFileCubit>(
      () => _i566.ReadFileCubit(
        billingRepository: gh<_i648.BillingRepository>(),
        documentRepository: gh<_i666.DocumentRepository>(),
      ),
    );
    gh.factory<_i226.ReportsCubit>(
      () => _i226.ReportsCubit(
        reportsRepository: gh<_i627.ReportsRepository>(),
        analysisService: gh<_i577.AnalysisService>(),
        loginInfoCubit: gh<_i603.LoginInfoCubit>(),
      ),
    );
    gh.factory<_i892.BillingHistoryCubit>(
      () => _i892.BillingHistoryCubit(
        billingRepository: gh<_i648.BillingRepository>(),
      ),
    );
    gh.factory<_i362.GetFilesCubit>(
      () =>
          _i362.GetFilesCubit(billingRepository: gh<_i648.BillingRepository>()),
    );
    gh.lazySingleton<_i793.IncludedServiceRepository>(
      () => _i793.IncludedServiceRepositoryImpl(
        gh<_i845.IncludedServiceDataSource>(),
      ),
    );
    gh.factory<_i259.HomeCubit>(
      () => _i259.HomeCubit(homeRepository: gh<_i253.HomeRepository>()),
    );
    gh.factory<_i48.RenewalRequestCubit>(
      () =>
          _i48.RenewalRequestCubit(homeRepository: gh<_i253.HomeRepository>()),
    );
    gh.lazySingleton<_i209.ChatMembersRepository>(
      () => _i209.ChatMembersRepositoryImpl(
        gh<_i1002.ChatMembersRemoteDataSource>(),
      ),
    );
    gh.factory<_i872.GetCustomersUseCase>(
      () => _i872.GetCustomersUseCase(gh<_i209.ChatMembersRepository>()),
    );
    gh.factory<_i932.GetEmployeesUseCase>(
      () => _i932.GetEmployeesUseCase(gh<_i209.ChatMembersRepository>()),
    );
    gh.factory<_i94.ContractsCubit>(
      () => _i94.ContractsCubit(
        repository: gh<_i793.IncludedServiceRepository>(),
        loginInfoCubit: gh<_i603.LoginInfoCubit>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i251.RegisterModule {}

class _$NetworkModule extends _i1063.NetworkModule {}
