import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tadween/core/constant/styles/theme/theme_cubit.dart';
import 'package:tadween/core/constant/values/app_assets.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/widgets/app_spacer.dart';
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
  bool isLastPage = false;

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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              AppSpacer(heightRatio: 0.5),
              Row(
                spacing: 8,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: _toggleLanguage,
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context).cardColor,
                      radius: 28.r,
                      child: Icon(
                        Icons.language,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      context.read<ThemeCubit>().toggleTheme();
                    },
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context).cardColor,
                      radius: 28.r,
                      child: Icon(
                        Theme.of(context).brightness == Brightness.dark
                            ? Icons.light_mode
                            : Icons.dark_mode,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 500.ms, delay: 100.ms),

              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) {
                    setState(
                      () => isLastPage = index == onboardingData.length - 1,
                    );
                  },
                  itemCount: onboardingData.length,
                  itemBuilder: (context, index) {
                    final item = onboardingData[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Hero(
                              tag: item.image,
                              child: Container(
                                padding: EdgeInsets.all(24.sp),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(28.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 15,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  item.image,
                                  width: 260.sp,
                                  height: 260.sp,
                                ),
                              ),
                            )
                            .animate()
                            .fadeIn(duration: 800.ms)
                            .slideY(begin: 0.15, end: 0),
                        AppSpacer(heightRatio: 2.5),
                        Text(
                              item.title.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyles.bold22.copyWith(
                                fontSize: 22.sp,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            )
                            .animate(delay: 200.ms)
                            .fadeIn(duration: 700.ms)
                            .slideY(begin: 0.1, end: 0),

                        AppSpacer(heightRatio: 1),
                        Text(
                              item.description.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyles.regular16.copyWith(
                                height: 1.6,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            )
                            .animate(delay: 400.ms)
                            .fadeIn(duration: 700.ms)
                            .slideY(begin: 0.1, end: 0),
                      ],
                    );
                  },
                ),
              ),
              AppSpacer(heightRatio: 1.5),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: SmoothPageIndicator(
                  key: ValueKey(Theme.of(context).brightness),
                  controller: _controller,
                  count: onboardingData.length,
                  effect: ExpandingDotsEffect(
                    activeDotColor: Theme.of(context).colorScheme.primary,
                    dotColor:
                        Theme.of(context).brightness == Brightness.dark
                            ? Colors.white24
                            : AppColors.greyLight,
                    dotHeight: 8,
                    dotWidth: 8,
                    spacing: 6,
                  ),
                ),
              ),
              AppSpacer(heightRatio: 2.5),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                      onPressed: () {
                        if (isLastPage) {
                          context.read<LoginInfoCubit>().finishOnBoarding();
                          appNavigator.popUtill(screen: const LoginScreen());
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeInOutCubic,
                          );
                        }
                      },
                      child: Text(
                        isLastPage
                            ? LocaleKeys.get_started.tr()
                            : LocaleKeys.next.tr(),
                        style: TextStyles.bold16,
                      ),
                    )
                    .animate(delay: 800.ms)
                    .fadeIn(duration: 600.ms)
                    .scale(begin: const Offset(0.9, 0.9)),
              ),
              TextButton(
                onPressed: () {
                  appNavigator.popUtill(screen: const LoginScreen());
                  context.read<LoginInfoCubit>().finishOnBoarding();
                },
                child: Text(
                  LocaleKeys.skip.tr(),
                  style: TextStyles.bold14.copyWith(color: AppColors.greyDark),
                ),
              ).animate(delay: 900.ms).fadeIn(duration: 600.ms),
              AppSpacer(heightRatio: 1.5),
            ],
          ),
        ),
      ),
    );
  }
}
