import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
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
  bool isLastPage = false;
  int currentPage = 0;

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
  ];

  void _toggleLanguage() {
    final newLocale =
        context.locale.languageCode == 'en'
            ? const Locale('ar')
            : const Locale('en');
    context.setLocale(newLocale);
  }

  void _navigateToLogin() {
    context.read<LoginInfoCubit>().finishOnBoarding();
    appNavigator.popUtill(screen: const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
                isDark
                    ? [
                      Theme.of(context).scaffoldBackgroundColor,
                      Theme.of(
                        context,
                      ).scaffoldBackgroundColor.withValues(alpha: 0.95),
                    ]
                    : [
                      Theme.of(context).scaffoldBackgroundColor,
                      Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.02),
                    ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                // Top Controls with refined spacing
                AppSpacer(heightRatio: 0.8),
                _buildTopControls(context, isDark),

                // Main Content
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                        isLastPage = index == onboardingData.length - 1;
                      });
                    },
                    itemCount: onboardingData.length,
                    itemBuilder:
                        (context, index) => _buildPage(context, index, isDark),
                  ),
                ),

                // Bottom Section
                _buildBottomSection(context, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopControls(BuildContext context, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildControlButton(
          context,
          icon: Icons.language_rounded,
          onTap: _toggleLanguage,
          delay: 100,
        ),
        SizedBox(width: 12.w),
        _buildControlButton(
          context,
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onTap: () => context.read<ThemeCubit>().toggleTheme(),
          delay: 200,
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0);
  }

  Widget _buildControlButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
    required int delay,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 52.r,
            height: 52.r,
            decoration: BoxDecoration(
              color:
                  isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color:
                    isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.04),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Theme.of(context).iconTheme.color,
              size: 24.sp,
            ),
          ),
        )
        .animate(delay: delay.ms)
        .scale(
          begin: const Offset(0.8, 0.8),
          duration: 400.ms,
          curve: Curves.easeOutBack,
        );
  }

  Widget _buildPage(BuildContext context, int index, bool isDark) {
    final item = onboardingData[index];
    final isCurrentPage = index == currentPage;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Image Container with modern styling
        Expanded(
          child: AnimatedScale(
            scale: isCurrentPage ? 1.0 : 0.95,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            child: Container(
                  margin: EdgeInsets.symmetric(vertical: 20.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32.r),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        blurRadius: 40,
                        spreadRadius: 0,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32.r),
                    child: Hero(
                      tag: item.image,
                      child: Image.asset(
                        item.image,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                )
                .animate(key: ValueKey(index))
                .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
          ),
        ),

        AppSpacer(heightRatio: 3),

        // Title
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Text(
            item.title.tr(),
            key: ValueKey('title_$index'),
            textAlign: TextAlign.center,
            style: TextStyles.regular16.copyWith(
              fontSize: 20.sp,
              height: 1.3,
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ),

        AppSpacer(heightRatio: 1.2),

        // Description
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              item.description.tr(),
              key: ValueKey('desc_$index'),
              textAlign: TextAlign.center,
              style: TextStyles.bold20.copyWith(
                // height: 1.7,
                //fontSize: 15.sp,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),

        AppSpacer(heightRatio: 1),
      ],
    );
  }

  Widget _buildBottomSection(BuildContext context, bool isDark) {
    return Column(
      children: [
        AppSpacer(heightRatio: 2),

        // Page Indicator
        AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: SmoothPageIndicator(
                key: ValueKey('${Theme.of(context).brightness}_$currentPage'),
                controller: _controller,
                count: onboardingData.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: Theme.of(context).colorScheme.primary,
                  dotColor:
                      isDark
                          ? Colors.white.withValues(alpha: 0.2)
                          : AppColors.greyLight,
                  dotHeight: 10.h,
                  dotWidth: 10.w,
                  expansionFactor: 4,
                  spacing: 8.w,
                  strokeWidth: 1.5,
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms, delay: 600.ms)
            .scale(begin: const Offset(0.8, 0.8)),

        AppSpacer(heightRatio: 3),

        // Primary Button
        _buildPrimaryButton(context, isDark),

        // Skip Button
        _buildSkipButton(context),

        AppSpacer(heightRatio: 1.5),
      ],
    );
  }

  Widget _buildPrimaryButton(BuildContext context, bool isDark) {
    return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          height: 56.h,
          child: ElevatedButton(
            onPressed: () {
              if (isLastPage) {
                _navigateToLogin();
              } else {
                _controller.nextPage(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOutCubic,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 16.h),
            ).copyWith(
              overlayColor: WidgetStateProperty.resolveWith<Color>((states) {
                if (states.contains(WidgetState.pressed)) {
                  return Colors.white.withValues(alpha: 0.1);
                }
                return Colors.transparent;
              }),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: Text(
                isLastPage ? LocaleKeys.get_started.tr() : LocaleKeys.next.tr(),
                key: ValueKey(isLastPage),
                style: TextStyles.bold16.copyWith(
                  color: Colors.white,
                  fontSize: 16.sp,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        )
        .animate(delay: 700.ms)
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOut);
  }

  Widget _buildSkipButton(BuildContext context) {
    return TextButton(
      onPressed: _navigateToLogin,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      child: Text(
        LocaleKeys.skip.tr(),
        style: TextStyles.bold14.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          fontSize: 14.sp,
          letterSpacing: 0.3,
        ),
      ),
    ).animate(delay: 800.ms).fadeIn(duration: 500.ms);
  }
}
