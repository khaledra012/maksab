import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/app_assets.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/widgets/app_spacer.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(0.0.sp),
              child: Image.asset(AppAssets.imagesSlogan, height: 150),
            ),
          ),
        ),
        const AppSpacer(heightRatio: 1),
        Text(
          title,
          style: TextStyles.bold24.copyWith(
            color: Theme.of(context).primaryColor,
          ),
        ),
        const AppSpacer(heightRatio: 0.5),
        Text(
          subtitle,
          style: TextStyles.regular18.copyWith(color: AppColors.greyLight),
        ),
      ],
    );
  }
}
