import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/fonts.dart';
import 'package:maksab/core/constant/values/size_config.dart';
import 'package:maksab/core/constant/values/text_styles.dart';

class AppDarkTheme {
  static AppBarTheme appBarTheme = AppBarTheme(
    backgroundColor: AppColors.darkBackground,
    centerTitle: true,
    toolbarHeight: 70.h,
    iconTheme: const IconThemeData(color: AppColors.iconsDark),
    foregroundColor: AppColors.white,
    actionsIconTheme: const IconThemeData(color: AppColors.white),
    titleTextStyle: TextStyles.bold24.copyWith(
      fontFamily: AppFonts.almarai,
      color: AppColors.white,
    ),
  );

  static ElevatedButtonThemeData elevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.skyBlue,
      foregroundColor: AppColors.white,
      textStyle: TextStyles.semiBold18.copyWith(fontFamily: AppFonts.almarai),
      elevation: 0.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.hPadding,
        vertical: 16,
      ),
    ),
  );

  static OutlinedButtonThemeData outlinedButtonTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      elevation: 0.0,
      textStyle: TextStyles.semiBold18.copyWith(
        fontFamily: AppFonts.almarai,
        color: AppColors.white,
      ),
      foregroundColor: AppColors.white,
      backgroundColor: AppColors.textFieldDark,
      side: const BorderSide(color: AppColors.white),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.white),
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.hPadding,
        vertical: 16,
      ),
    ),
  );

  static DropdownMenuThemeData dropdownMenuThemeData = DropdownMenuThemeData(
    inputDecorationTheme: InputDecorationTheme(
      suffixIconColor: AppColors.skyBlue,
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.greyLight),
        borderRadius: BorderRadius.circular(SizeConfig.radius * 0.5),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: SizeConfig.hPadding,
        vertical: SizeConfig.vPadding,
      ),
    ),
  );

  static ThemeData mainThemeData = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    fontFamily: AppFonts.almarai,
    primaryColor: AppColors.skyBlue,
    colorScheme: ColorScheme.dark(
      primary: AppColors.skyBlue,
      surface: AppColors.darkCard,
      onPrimary: AppColors.white,
      secondary: AppColors.skyBlue.withValues(alpha: 0.8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: InputBorder.none,
      filled: true,
      fillColor: AppColors.textFieldDark,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      labelStyle: TextStyles.regular16.copyWith(color: AppColors.white),
      hintStyle: TextStyles.regular16.copyWith(color: AppColors.greyLight),
      floatingLabelStyle: TextStyles.semiBold16.copyWith(
        color: AppColors.skyBlue,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.skyBlue),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide.none,
      ),
    ),
    dropdownMenuTheme: dropdownMenuThemeData,
    appBarTheme: appBarTheme,
    outlinedButtonTheme: outlinedButtonTheme,
    elevatedButtonTheme: elevatedButtonTheme,
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) {
        return Container(
          margin: EdgeInsetsDirectional.only(start: 4.sp),
          height: 50.sp,
          width: 50.sp,
          decoration: const BoxDecoration(
            color: AppColors.darkCard,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.white,
              size: 20.sp,
            ),
          ),
        );
      },
    ),
  );
}
