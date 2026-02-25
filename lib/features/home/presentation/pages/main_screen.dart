import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/home/presentation/cubit/bottom_nav_cubit.dart';
import 'package:maksab/features/home/presentation/widgets/bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  DateTime? currentBackPressTime;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BottomNavCubit>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) async {
        DateTime now = DateTime.now();

        if (currentBackPressTime == null ||
            now.difference(currentBackPressTime!) >
                const Duration(seconds: 2)) {
          currentBackPressTime = now;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(15.r)),
              ),
              backgroundColor: AppColors.primary,
              content: Text(
                LocaleKeys.press_again_to_exit.tr(),
                style: TextStyles.bold16,
              ),
            ),
          );
          return;
        }

        SystemNavigator.pop();
      },
      child: Scaffold(
        body: cubit.screens[cubit.state],
        bottomNavigationBar: const BottomNavBar(),
      ),
    );
  }
}
