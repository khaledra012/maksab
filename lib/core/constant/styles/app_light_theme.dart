import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../values/colors.dart';
import '../values/fonts.dart';
import '../values/size_config.dart';
import '../values/text_styles.dart';

class AppLightTheme {
  static AppBarTheme appBarTheme = AppBarTheme(
    backgroundColor: AppColors.white,
    centerTitle: true,
    toolbarHeight: 70.h,
    iconTheme: const IconThemeData(color: AppColors.primary),
    foregroundColor: AppColors.black,
    actionsIconTheme: const IconThemeData(color: AppColors.primary),
    titleTextStyle: TextStyles.bold24.copyWith(
      fontFamily: AppFonts.almarai,
      color: AppColors.primary,
    ),
  );

  static ElevatedButtonThemeData elevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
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
        color: AppColors.primary,
      ),
      foregroundColor: AppColors.primary,
      side: const BorderSide(color: AppColors.primary),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.primary),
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
      suffixIconColor: AppColors.primary,
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.greyDark),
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
    scaffoldBackgroundColor: AppColors.scaffoldBackgroundColor,
    inputDecorationTheme: InputDecorationTheme(
      border: InputBorder.none,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.red),
      ),
      filled: true,
      fillColor: AppColors.textFieldBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      labelStyle: TextStyles.regular16.copyWith(color: AppColors.primary),
      hintStyle: TextStyles.regular16.copyWith(color: AppColors.primary),
      floatingLabelStyle: TextStyles.semiBold16.copyWith(
        color: AppColors.primary,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide.none,
      ),
    ),
    dropdownMenuTheme: dropdownMenuThemeData,
    fontFamily: AppFonts.almarai,
    primaryColor: AppColors.primary,
    colorScheme: ColorScheme.fromSwatch().copyWith(primary: AppColors.primary),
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
            color: AppColors.textFieldBackground,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary,
              size: 20.sp,
            ),
          ),
        );
      },
    ),
  );
}
