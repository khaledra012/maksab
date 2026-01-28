import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/widgets/app_spacer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class AppErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const AppErrorWidget({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.sp),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            errorMessage,
            style: TextStyles.bold16,
            textAlign: TextAlign.center,
          ),
          AppSpacer(),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.refresh),
            label: Text(LocaleKeys.retry.tr()),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              side: BorderSide(color: Theme.of(context).colorScheme.primary),
              textStyle: TextStyles.bold16,
            ),
          ),
        ],
      ),
    );
  }
}
