import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/app_assets.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/features/auth/presentation/pages/login_screen.dart';
import 'package:tadween/features/auth/presentation/pages/on_boarding_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/features/chat/presentation/pages/all_rooms_screen.dart';
import 'package:tadween/features/home/presentation/pages/main_screen.dart';
import 'package:tadween/injection_container.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    final loginInfoCubit = sl<LoginInfoCubit>();
    loginInfoCubit.init();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 6));
    _handleSplashDirections();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemedBackground(
        child: Stack(
          children: [
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.08),
                          Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.02),
                        ],
                      ),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    begin: const Offset(0.9, 0.9),
                    end: const Offset(1.1, 1.1),
                    duration: 4.seconds,
                    curve: Curves.easeInOut,
                  ),
            ),
            Positioned(
              bottom: -80,
              left: -80,
              child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.06),
                          Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.01),
                        ],
                      ),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    begin: const Offset(1.0, 1.0),
                    end: const Offset(1.2, 1.2),
                    duration: 5.seconds,
                    curve: Curves.easeInOut,
                  ),
            ),
            Positioned(
              top: 120,
              left: 30,
              child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.04),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .fadeIn(duration: 3.seconds)
                  .then()
                  .fadeOut(duration: 3.seconds),
            ),
            Positioned(
              bottom: 180,
              right: 40,
              child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.05),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .fadeIn(duration: 2.5.seconds)
                  .then()
                  .fadeOut(duration: 2.5.seconds),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                        padding: EdgeInsets.all(24.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white30,
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.12),
                              blurRadius: 30,
                              spreadRadius: 5,
                              offset: const Offset(0, 4),
                            ),
                            BoxShadow(
                              color: const Color(0xFFE0E7EF),
                              blurRadius: 15,
                              spreadRadius: 0,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          AppAssets.imagesLogo,
                          height: 160.sp,
                        ),
                      )
                      .animate()
                      .fadeIn(
                        duration: 1200.ms,
                        delay: 300.ms,
                        curve: Curves.easeInOut,
                      )
                      .scale(
                        begin: const Offset(0.7, 0.7),
                        end: const Offset(1.0, 1.0),
                        duration: 1400.ms,
                        delay: 300.ms,
                        curve: Curves.easeOutCubic,
                      )
                      .then(delay: 500.ms)
                      .shimmer(
                        duration: 2000.ms,
                        color: Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.15),
                      ),
                  SizedBox(height: 48.h),
                  ShaderMask(
                        shaderCallback:
                            (bounds) => LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Theme.of(context).primaryColor,
                                Theme.of(
                                  context,
                                ).primaryColor.withValues(alpha: 0.85),
                              ],
                            ).createShader(bounds),
                        child: Text(
                          LocaleKeys.app_name.tr(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            height: 1.2,
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 1000.ms, delay: 1500.ms)
                      .slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 1000.ms,
                        delay: 1500.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  SizedBox(height: 16.h),
                  Text(
                        LocaleKeys.app_slogan.tr(),
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.65),
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                          height: 1.4,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 1000.ms, delay: 2000.ms)
                      .slideY(
                        begin: 0.2,
                        end: 0,
                        duration: 1000.ms,
                        delay: 2000.ms,
                        curve: Curves.easeOutCubic,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSplashDirections() async {
    final loginInfoCubit = sl<LoginInfoCubit>();
    final isOnboardingDone = loginInfoCubit.finishedOnBoarding;
    final isLoggedIn = loginInfoCubit.hasUser;

    if (!isOnboardingDone) {
      appNavigator.popUtill(screen: OnboardingScreen());
      return;
    }
    if (isLoggedIn && loginInfoCubit.hasUser && loginInfoCubit.user != null) {
      if (loginInfoCubit.user!.isEmployee) {
        appNavigator.popUtill(screen: AllRoomsScreen());
      } else {
        appNavigator.popUtill(screen: MainScreen());
      }
    } else {
      appNavigator.popUtill(screen: LoginScreen());
    }
  }
}

class ThemedBackground extends StatelessWidget {
  final Widget child;
  const ThemedBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradient =
        isDark
            ? const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1E1E1E), Color(0xFF181818), Color(0xFF121212)],
            )
            : const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8F9FD), Color(0xFFEEF2F7), Color(0xFFE8EDF5)],
            );

    return Container(
      decoration: BoxDecoration(gradient: gradient),
      child: child,
    );
  }
}
