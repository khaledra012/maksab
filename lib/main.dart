import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_notifications_handler/firebase_notifications_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/util/navigator.dart';
import 'package:maksab/features/chat/presentation/pages/converstaion_screen.dart';
import 'package:maksab/features/included_service/presentation/pages/included_service_screen.dart';
import 'package:maksab/firebase_options.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/generated/codegen_loader.g.dart';
import 'package:maksab/injection_container.dart';
import 'package:maksab/app.dart';
import 'package:maksab/core/constant/bloc_observer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/auth/data/repositories/auth_repo_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  if (kDebugMode) Bloc.observer = AppBlocObserver();
  await EasyLocalization.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  await configureDependencies();
  runApp(
    EasyLocalization(
      supportedLocales: [const Locale('en'), const Locale('ar')],
      path: 'assets/lang',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      assetLoader: const CodegenLoader(),
      child: FirebaseNotificationsHandler(
        onTap: (details) => handleNotificationTap(details.firebaseMessage.data),
        onFcmTokenInitialize: (token) => _registerTokenIfUserLoggedIn(token),
        onFcmTokenUpdate: (token) => _registerTokenIfUserLoggedIn(token),
        localNotificationsConfiguration: LocalNotificationsConfiguration(
          androidConfig: AndroidNotificationsConfig(
            appIconGetter: (p0) => '@mipmap/ic_launcher',
          ),
        ),
        child: const App(),
      ),
    ),
  );
}

void handleNotificationTap(Map<String, dynamic> data) {
  final navigator = sl<AppNavigator>();
  if (!navigator.isInitialized) {
    navigator.setPendingNotification(data);
    return;
  }

  if (data.containsKey('RoomId')) {
    final roomId = int.tryParse(data['RoomId'].toString());
    final roomName = data['RoomName']?.toString() ?? LocaleKeys.chats.tr();
    if (roomId != null) {
      navigator.push(
        screen: ConversationScreen(roomId: roomId, roomName: roomName),
      );
    }
  } else if (data.containsKey('ContractId')) {
    navigator.push(screen: const IncludedServicesScreen());
  }
}

void _registerTokenIfUserLoggedIn(String? token) {
  if (token == null || token.isEmpty) return;
  try {
    final loginInfo = sl<LoginInfoCubit>();
    if (loginInfo.hasUser && loginInfo.user != null) {
      sl<AuthRepository>().registerDeviceToken(
        ownerId: loginInfo.user!.id.toString(),
        ownerType: loginInfo.user!.isEmployee ? "User" : "Customer",
        token: token,
      );
    }
  } catch (e) {
    debugPrint("Failed to register token: $e");
  }
}
