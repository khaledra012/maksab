import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tadween/core/constant/styles/theme/theme_cubit.dart';
import 'package:tadween/core/constant/values/app_assets.dart';
import 'package:tadween/features/auth/domain/entities/onboarding_entity.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/features/auth/presentation/pages/login_screen.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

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
          // Background Decorative Gradients
          Positioned(
            top: -100.h,
            right: -100.w,
            child: Container(
              width: 300.w,
              height: 300.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withValues(alpha: 0.05),
              ),
            ),
          ).animate().fadeIn(duration: 1.seconds),

          SafeArea(
            child: Column(
              children: [
                // Top Actions Bar
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 12.h,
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
                            color: colorScheme.onSurface.withValues(alpha: 0.5),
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

                // Main PageView content
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged:
                        (index) => setState(() => _currentPage = index),
                    itemCount: onboardingData.length,
                    itemBuilder: (context, index) {
                      final item = onboardingData[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Immersive Image Case
                            Container(
                              height: 320.h,
                              decoration: BoxDecoration(
                                color:
                                    isDark
                                        ? Colors.white.withValues(alpha: 0.03)
                                        : colorScheme.primary.withValues(
                                          alpha: 0.02,
                                        ),
                                borderRadius: BorderRadius.circular(40.r),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(40.r),
                                child: Image.asset(
                                      item.image,
                                      fit: BoxFit.cover,
                                    )
                                    .animate()
                                    .fadeIn(duration: 800.ms)
                                    .scale(
                                      begin: const Offset(0.8, 0.8),
                                      curve: Curves.easeOutBack,
                                    ),
                              ),
                            ),

                            SizedBox(height: 50.h),

                            Text(
                                  item.title.tr(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w900,
                                    color: colorScheme.onSurface,
                                    letterSpacing: -0.5,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 400.ms)
                                .slideY(begin: 0.2, end: 0),

                            SizedBox(height: 16.h),

                            Text(
                                  item.description.tr(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: colorScheme.onSurface.withValues(
                                      alpha: 0.5,
                                    ),
                                    height: 1.6,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 600.ms)
                                .slideY(begin: 0.2, end: 0),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Navigation Bar
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 32.w,
                    vertical: 40.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Page Indicator
                      SmoothPageIndicator(
                        controller: _controller,
                        count: onboardingData.length,
                        effect: ExpandingDotsEffect(
                          activeDotColor: colorScheme.primary,
                          dotColor: colorScheme.primary.withValues(alpha: 0.15),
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
              ],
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
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.04),
          shape: BoxShape.circle,
          border: Border.all(
            color: colorScheme.onSurface.withValues(alpha: 0.03),
          ),
        ),
        child: Icon(
          icon,
          color: colorScheme.onSurface.withValues(alpha: 0.7),
          size: 22.sp,
        ),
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
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(32.r),
          boxShadow: [
            BoxShadow(
              color: colorScheme.primary.withValues(alpha: 0.3),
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
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                    : Icon(
                      Icons.arrow_forward_ios_rounded,
                      key: const ValueKey('ar'),
                      color: Colors.white,
                      size: 24.sp,
                    ),
          ),
        ),
      ),
    );
  }
}
