import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
import 'package:maksab/core/widgets/spinner_loading.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class ConfirmActionDialog<TCubit extends Cubit<TState>, TState>
    extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String? cancelText;
  final Color confirmColor;
  final TCubit Function() cubitBuilder;
  final void Function(BuildContext context, TCubit cubit) onConfirm;
  final bool Function(TState state) isLoading;

  const ConfirmActionDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmText,
    required this.cubitBuilder,
    required this.onConfirm,
    required this.isLoading,
    this.cancelText,
    this.confirmColor = AppColors.red,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => cubitBuilder(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<TCubit>();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyles.semiBold18.copyWith(
                  color: Theme.of(context).primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const AppSpacer(heightRatio: 1),
              Text(
                message,
                style: TextStyles.regular20,
                textAlign: TextAlign.center,
              ),
              const AppSpacer(heightRatio: 1.5),
              Row(
                children: [
                  Expanded(
                    child: BlocBuilder<TCubit, TState>(
                      builder: (context, state) {
                        final loading = isLoading(state);
                        return Visibility(
                          visible: !loading,
                          replacement: const Center(child: SpinnerLoading()),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: confirmColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () => onConfirm(context, cubit),
                            child: Text(
                              confirmText,
                              style: TextStyles.bold16.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const AppSpacer(widthRatio: 1),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => appNavigator.pop(),
                      child: Text(
                        cancelText ?? LocaleKeys.cancel.tr(),
                        style: TextStyles.bold16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
