import 'package:injectable/injectable.dart';
import 'package:tadween/core/constant/styles/theme/theme_cubit.dart';
import 'package:tadween/core/service/cache_service.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:tadween/core/util/navigator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/home/presentation/cubit/bottom_nav_cubit.dart';
import 'package:tadween/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:tadween/injection_container.config.dart';

final GetIt sl = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<GetIt> configureDependencies() async => sl.init();

abstract class ServiceLocator {
  static List<BlocProvider<StateStreamableSource<Object?>>>
  globalBlocProviders = <BlocProvider<StateStreamableSource<Object?>>>[
    BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()),
    BlocProvider<BottomNavCubit>(create: (_) => sl<BottomNavCubit>()),
    BlocProvider<LoginInfoCubit>(create: (_) => sl<LoginInfoCubit>()),
    BlocProvider<DocumentCubit>(create: (_) => sl<DocumentCubit>()),
    BlocProvider<ChatCubit>(create: (_) => sl<ChatCubit>()),
    BlocProvider<ReportsCubit>(create: (_) => sl<ReportsCubit>()),
  ];
}

ApiBaseHelper get apiBaseHelper => sl<ApiBaseHelper>();
CacheService get cacheService => sl<CacheService>();
AppNavigator get appNavigator => sl<AppNavigator>();
