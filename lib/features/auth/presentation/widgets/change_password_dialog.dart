import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/util/validator.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
import 'package:maksab/core/widgets/cubit_loading_button.dart';
import 'package:maksab/core/widgets/password_text_form_field.dart';
import 'package:maksab/features/auth/presentation/cubit/change_password/change_password_cubit.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog>
    with SingleTickerProviderStateMixin {
  late TextEditingController oldPasswordController;
  late TextEditingController newPasswordController;
  late TextEditingController confirmPasswordController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    oldPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChangePasswordCubit>(
      create: (_) => sl<ChangePasswordCubit>(),
      child: BlocBuilder<ChangePasswordCubit, ChangePasswordState>(
        builder: (context, state) {
          return SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Text(
                          LocaleKeys.change_password.tr(),
                          style: TextStyles.bold20.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const AppSpacer(heightRatio: 1.5),
                      PasswordTextFormField(
                        controller: oldPasswordController,
                        lable: LocaleKeys.current_password.tr(),
                        validator: (value) => Validator.password(value),
                      ),
                      const AppSpacer(heightRatio: 1.5),
                      PasswordTextFormField(
                        controller: newPasswordController,
                        lable: LocaleKeys.new_password.tr(),
                        validator: (value) => Validator.password(value),
                      ),
                      const AppSpacer(heightRatio: 1.5),

                      PasswordTextFormField(
                        controller: confirmPasswordController,
                        lable: LocaleKeys.enter_new_password.tr(),
                        validator:
                            (value) => Validator.confirmPassword(
                              value,
                              newPasswordController.text,
                            ),
                      ),
                      const AppSpacer(heightRatio: 2),
                      CubitLoadingButton<
                        ChangePasswordCubit,
                        ChangePasswordState,
                        ChangePasswordLoadingState
                      >(
                        title: LocaleKeys.send.tr(),
                        onTap: () {
                          if (!_formKey.currentState!.validate()) return;

                          context.read<ChangePasswordCubit>().changePassword(
                            oldPasswordController.text.trim(),
                            newPasswordController.text.trim(),
                          );

                          FocusScope.of(context).unfocus();
                        },
                      ),

                      const AppSpacer(heightRatio: 1),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
