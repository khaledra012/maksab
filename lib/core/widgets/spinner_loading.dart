import 'package:tadween/core/constant/values/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SpinnerLoading extends StatelessWidget {
  const SpinnerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.imagesSpinnerLoading,
      height: 60.h,
      color: Theme.of(context).primaryColor,
      width: 60.w,
    );
  }
}
