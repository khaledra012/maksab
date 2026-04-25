import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/styles/theme/theme_cubit.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
import 'package:maksab/core/widgets/confirm_action_dialog.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/auth/presentation/cubit/logout/logout_cubit.dart';
import 'package:maksab/features/auth/presentation/widgets/change_password_dialog.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = context.read<LoginInfoCubit>().user;
    return Drawer(
      width: 320.w,
      backgroundColor: colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withValues(alpha: 0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30.r,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: const Icon(
                    Icons.person,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  user!.name,
                  style: const TextStyle(
                    fontSize: 19,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  user.email,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h),

          _DrawerItem(
            icon: Icons.language_outlined,
            label: LocaleKeys.change_language.tr(),
            onTap: () => _showLanguagePopup(context),
          ),

          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, state) {
              final isDark = state is DarkAppTheme;
              return SwitchListTile.adaptive(
                inactiveThumbColor: colorScheme.primary.withValues(alpha: 0.7),
                inactiveTrackColor: AppColors.primary.withValues(alpha: 0.15),
                title: Text(
                  LocaleKeys.dark_mode.tr(),
                  style: TextStyles.bold16,
                ),
                secondary: Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.dark_mode, size: 22),
                ),
                value: isDark,
                onChanged: (val) async {
                  if (val) {
                    await context.read<ThemeCubit>().setDarkTheme();
                  } else {
                    await context.read<ThemeCubit>().setLightTheme();
                  }
                },
              );
            },
          ),

          if (context.read<LoginInfoCubit>().isClient)
            _DrawerItem(
              icon: Icons.lock_outline,
              label: LocaleKeys.change_password.tr(),
              onTap:
                  () => appNavigator.showDialog(
                    child: const ChangePasswordDialog(),
                  ),
            ),
          const Spacer(),
          const Divider(),
          _DrawerItem(
            icon: Icons.logout,
            label: LocaleKeys.logout.tr(),
            color: Colors.red,
            onTap: () {
              appNavigator.showDialog(
                child: BlocProvider(
                  create: (context) => sl<LogoutCubit>(),
                  child: ConfirmActionDialog<LogoutCubit, LogoutState>(
                    title: LocaleKeys.logout.tr(),
                    message: LocaleKeys.are_you_sure_logout_app.tr(),
                    confirmText: LocaleKeys.logout.tr(),
                    cubitBuilder: () => sl<LogoutCubit>(),
                    isLoading: (state) => state is LogoutLoadingState,
                    onConfirm: (context, cubit) {
                      cubit.logoutEvent(
                        context.read<LoginInfoCubit>().user!.refreshToken!,
                      );
                    },
                  ),
                ),
              );
            },
          ),
          const AppSpacer(heightRatio: 2),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 4.h),
      leading: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: (color ?? colorScheme.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color ?? colorScheme.primary, size: 22),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color ?? colorScheme.onSurface,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }
}

void _showLanguagePopup(BuildContext context) {
  final currentLang = context.locale.languageCode;

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => const SizedBox(),
    transitionBuilder: (_, anim, _, child) {
      return Transform.scale(
        scale: Curves.easeOutBack.transform(anim.value),
        child: Opacity(
          opacity: anim.value,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                const Icon(Icons.language_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  LocaleKeys.change_language.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LanguageOptionTile(
                  flag: "🇺🇸",
                  language: "English",
                  selected: currentLang == 'en',
                  onTap: () {
                    context.setLocale(const Locale('en'));
                    Navigator.pop(context);
                  },
                ),
                const Divider(height: 12),
                _LanguageOptionTile(
                  flag: "🇸🇦",
                  language: "العربية",
                  selected: currentLang == 'ar',
                  onTap: () {
                    context.setLocale(const Locale('ar'));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _LanguageOptionTile extends StatelessWidget {
  final String flag;
  final String language;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionTile({
    required this.flag,
    required this.language,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 10.sp),
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                language,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? primary : null,
                  fontSize: 16,
                ),
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: primary, size: 22),
          ],
        ),
      ),
    );
  }
}
