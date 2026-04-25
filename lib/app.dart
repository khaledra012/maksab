import 'package:maksab/core/constant/styles/theme/theme_cubit.dart';
import 'package:maksab/core/constant/values/size_config.dart';
import 'package:maksab/core/util/navigator.dart';
import 'package:maksab/features/auth/presentation/pages/splash_screen.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      sl<ThemeCubit>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 971),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        SizeConfig().init(context);
        return MultiBlocProvider(
          providers: ServiceLocator.globalBlocProviders,
          child: BlocBuilder<ThemeCubit, ThemeState>(
            builder: (BuildContext context, ThemeState state) {
              return MaterialApp(
                themeAnimationCurve: Curves.fastOutSlowIn,
                themeAnimationDuration: const Duration(milliseconds: 300),
                debugShowCheckedModeBanner: false,
                onGenerateTitle:
                    (BuildContext context) => LocaleKeys.app_name.tr(),
                theme: state.themeData,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                navigatorKey: sl<AppNavigator>().navigatorKey,
                home: const SplashScreen(),
              );
            },
          ),
        );
      },
    );
  }
}
