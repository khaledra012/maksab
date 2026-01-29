import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/app_assets.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/auth/presentation/pages/login_screen.dart';
import 'package:maksab/features/auth/presentation/pages/on_boarding_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/chat/presentation/pages/all_rooms_screen.dart';
import 'package:maksab/features/home/presentation/pages/main_screen.dart';
import 'package:maksab/injection_container.dart';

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: ThemedBackground(
        child: Stack(
          children: [
            // Animated Background Blobs
            Positioned(
              top: -120,
              right: -120,
              child: Container(
                    width: 350,
                    height: 350,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          theme.primaryColor.withValues(alpha: 0.15),
                          theme.primaryColor.withValues(alpha: 0.05),
                          theme.primaryColor.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.0, 1.0),
                    duration: 4.seconds,
                    curve: Curves.easeInOut,
                  ),
            ),

            Positioned(
              bottom: -100,
              left: -100,
              child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          theme.primaryColor.withValues(alpha: 0.12),
                          theme.primaryColor.withValues(alpha: 0.04),
                          theme.primaryColor.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    begin: const Offset(1.0, 1.0),
                    end: const Offset(1.15, 1.15),
                    duration: 5.seconds,
                    curve: Curves.easeInOut,
                  ),
            ),

            // Floating Particles
            ...List.generate(6, (index) {
              final positions = [
                {'top': 100.0, 'left': 40.0, 'size': 8.0},
                {'top': 160.0, 'right': 60.0, 'size': 12.0},
                {'top': 280.0, 'left': 80.0, 'size': 6.0},
                {'bottom': 220.0, 'right': 50.0, 'size': 10.0},
                {'bottom': 320.0, 'left': 100.0, 'size': 8.0},
                {'top': 380.0, 'right': 120.0, 'size': 7.0},
              ];

              final pos = positions[index];
              final size = pos['size'] as double;

              return Positioned(
                top: pos['top'],
                bottom: pos['bottom'],
                left: pos['left'],
                right: pos['right'],
                child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            theme.primaryColor.withValues(alpha: 0.4),
                            theme.primaryColor.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .fadeIn(duration: (2 + index * 0.3).seconds)
                    .then()
                    .fadeOut(duration: (2 + index * 0.3).seconds)
                    .then(delay: (0.5 + index * 0.2).seconds),
              );
            }),

            // Main Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Premium Logo Container
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer Glow Ring
                      Container(
                            width: 200.w,
                            height: 200.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  theme.primaryColor.withValues(alpha: 0.0),
                                  theme.primaryColor.withValues(alpha: 0.1),
                                  theme.primaryColor.withValues(alpha: 0.0),
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              ),
                            ),
                          )
                          .animate(onPlay: (controller) => controller.repeat())
                          .scale(
                            begin: const Offset(0.95, 0.95),
                            end: const Offset(1.05, 1.05),
                            duration: 3.seconds,
                            curve: Curves.easeInOut,
                          ),

                      // Logo Card Container
                      Container(
                            padding: EdgeInsets.all(32.r),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(32.r),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors:
                                    isDark
                                        ? [
                                          theme.cardColor.withValues(
                                            alpha: 0.4,
                                          ),
                                          theme.cardColor.withValues(
                                            alpha: 0.2,
                                          ),
                                        ]
                                        : [
                                          Colors.white.withValues(alpha: 0.9),
                                          Colors.white.withValues(alpha: 0.7),
                                        ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.primaryColor.withValues(
                                    alpha: 0.2,
                                  ),
                                  blurRadius: 40,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 10),
                                ),
                                BoxShadow(
                                  color:
                                      isDark
                                          ? Colors.black.withValues(alpha: 0.3)
                                          : Colors.black.withValues(
                                            alpha: 0.08,
                                          ),
                                  blurRadius: 30,
                                  spreadRadius: -5,
                                  offset: const Offset(0, 15),
                                ),
                              ],
                              border: Border.all(
                                color: theme.primaryColor.withValues(
                                  alpha: 0.2,
                                ),
                                width: 1.5,
                              ),
                            ),
                            child: Image.asset(
                              AppAssets.imagesSlogan,
                              width: 120.w,
                              height: 120.w,
                              fit: BoxFit.contain,
                            ),
                          )
                          .animate()
                          .fadeIn(
                            duration: 1000.ms,
                            delay: 200.ms,
                            curve: Curves.easeOut,
                          )
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1.0, 1.0),
                            duration: 1200.ms,
                            delay: 200.ms,
                            curve: Curves.easeOutBack,
                          )
                          .then(delay: 400.ms)
                          .shimmer(
                            duration: 2000.ms,
                            color: theme.primaryColor.withValues(alpha: 0.3),
                          ),
                    ],
                  ),

                  SizedBox(height: 56.h),

                  // App Name with Premium Gradient
                  ShaderMask(
                        shaderCallback:
                            (bounds) => LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                theme.primaryColor,
                                theme.primaryColor.withValues(alpha: 0.7),
                              ],
                            ).createShader(bounds),
                        child: Text(
                          LocaleKeys.app_name.tr(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 38.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            height: 1.2,
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 900.ms, delay: 1400.ms)
                      .slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 1000.ms,
                        delay: 1400.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  SizedBox(height: 12.h),

                  // Slogan with Decorative Line
                  Column(
                    children: [
                      Container(
                            width: 40.w,
                            height: 3.h,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  theme.primaryColor.withValues(alpha: 0.0),
                                  theme.primaryColor.withValues(alpha: 0.6),
                                  theme.primaryColor.withValues(alpha: 0.0),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 800.ms, delay: 1800.ms)
                          .scaleX(
                            begin: 0.0,
                            end: 1.0,
                            duration: 800.ms,
                            delay: 1800.ms,
                          ),

                      SizedBox(height: 16.h),

                      Text(
                            LocaleKeys.app_slogan.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color
                                  ?.withValues(alpha: 0.6),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.5,
                              height: 1.5,
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 900.ms, delay: 2000.ms)
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 900.ms,
                            delay: 2000.ms,
                            curve: Curves.easeOutCubic,
                          ),
                    ],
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
            ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1A1A1A),
                const Color(0xFF141414),
                const Color(0xFF0F0F0F),
              ],
              stops: const [0.0, 0.5, 1.0],
            )
            : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFFAFBFD),
                const Color(0xFFF5F7FA),
                const Color(0xFFEFF2F7),
              ],
              stops: const [0.0, 0.5, 1.0],
            );

    return Container(
      decoration: BoxDecoration(gradient: gradient),
      child: child,
    );
  }
}
