import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:maksab/core/constant/styles/theme/theme_cubit.dart';
import 'package:maksab/core/constant/values/app_assets.dart';
import 'package:maksab/features/auth/domain/entities/onboarding_entity.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/auth/presentation/pages/login_screen.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  bool get isLastPage => _currentPage == onboardingData.length - 1;

  final List<OnboardingEntity> onboardingData = [
    OnboardingEntity(
      image: AppAssets.imagesOnboarding1,
      title: LocaleKeys.auth_on_boarding_title1,
      description: LocaleKeys.auth_on_boarding_description1,
    ),
    OnboardingEntity(
      image: AppAssets.imagesOnboarding2,
      title: LocaleKeys.auth_on_boarding_title2,
      description: LocaleKeys.auth_on_boarding_description2,
    ),
    OnboardingEntity(
      image: AppAssets.imagesOnboarding3,
      title: LocaleKeys.auth_on_boarding_title3,
      description: LocaleKeys.auth_on_boarding_description3,
    ),
  ];

  void _toggleLanguage() {
    final newLocale =
        context.locale.languageCode == 'en'
            ? const Locale('ar')
            : const Locale('en');
    context.setLocale(newLocale);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Stack(
        children: [
          // Full-screen PageView with images as the bottom layer
          PageView.builder(
            controller: _controller,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: onboardingData.length,
            itemBuilder: (context, index) {
              final item = onboardingData[index];
              return Stack(
                children: [
                  // Full screen image extending to all edges
                  Positioned.fill(
                    child: Image.asset(item.image, fit: BoxFit.cover)
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .scale(
                          begin: const Offset(0.95, 0.95),
                          curve: Curves.easeOutBack,
                        ),
                  ),

                  // Linear gradient overlay (dark at bottom, lighter at top for status bar)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.85),
                            Colors.black.withValues(alpha: 0.65),
                            Colors.black.withValues(alpha: 0.4),
                            Colors.black.withValues(alpha: 0.2),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.25, 0.5, 0.7, 1.0],
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                  ),

                  // Text content positioned at bottom over the gradient
                  Positioned(
                    bottom: 140.h,
                    left: 24.w,
                    right: 24.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                              item.title.tr(),
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 36.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -1,
                                height: 1.2,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    offset: const Offset(0, 2),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            )
                            .animate()
                            .fadeIn(delay: 400.ms)
                            .slideY(begin: 0.3, end: 0),

                        SizedBox(height: 16.h),

                        Text(
                              item.description.tr(),
                              textAlign: TextAlign.start,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 17.sp,
                                color: Colors.white.withValues(alpha: 0.9),
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    offset: const Offset(0, 1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            )
                            .animate()
                            .fadeIn(delay: 600.ms)
                            .slideY(begin: 0.3, end: 0),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          // Top Actions Bar - positioned on top with subtle gradient background
          SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildActionCircle(
                    icon: Icons.language_rounded,
                    onTap: _toggleLanguage,
                    context: context,
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<LoginInfoCubit>().finishOnBoarding();
                      appNavigator.popUtill(screen: const LoginScreen());
                    },
                    child: Text(
                      LocaleKeys.skip.tr(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  _buildActionCircle(
                    icon:
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                    onTap: () => context.read<ThemeCubit>().toggleTheme(),
                    context: context,
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.2, end: 0),
          ),

          // Bottom Navigation Bar - positioned on top
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Page Indicator - now white to stand out on images
                    SmoothPageIndicator(
                      controller: _controller,
                      count: onboardingData.length,
                      effect: ExpandingDotsEffect(
                        activeDotColor: Colors.white,
                        dotColor: Colors.white.withValues(alpha: 0.3),
                        dotHeight: 10.h,
                        dotWidth: 10.w,
                        expansionFactor: 3.5,
                      ),
                    ),

                    // Next / Get Started Button
                    _buildNextButton(context, colorScheme),
                  ],
                ),
              ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5, end: 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCircle({
    required IconData icon,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 22.sp),
      ),
    );
  }

  Widget _buildNextButton(BuildContext context, ColorScheme colorScheme) {
    return InkWell(
      onTap: () {
        if (isLastPage) {
          context.read<LoginInfoCubit>().finishOnBoarding();
          appNavigator.popUtill(screen: const LoginScreen());
        } else {
          _controller.nextPage(duration: 600.ms, curve: Curves.easeOutQuart);
        }
      },
      child: AnimatedContainer(
        duration: 400.ms,
        width: isLastPage ? 160.w : 64.w,
        height: 64.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: 300.ms,
            child:
                isLastPage
                    ? Text(
                      LocaleKeys.get_started.tr(),
                      key: const ValueKey('gt'),
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                    : Icon(
                      Icons.arrow_forward_ios_rounded,
                      key: const ValueKey('ar'),
                      color: colorScheme.primary,
                      size: 24.sp,
                    ),
          ),
        ),
      ),
    );
  }
}
