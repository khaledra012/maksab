import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/size_config.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/util/validator.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
import 'package:maksab/core/widgets/cubit_loading_button.dart';
import 'package:maksab/core/widgets/password_text_form_field.dart';
import 'package:maksab/features/auth/presentation/cubit/login/login_cubit.dart';
import 'package:maksab/features/auth/presentation/widgets/auth_header.dart';
import 'package:maksab/features/auth/presentation/widgets/role_item.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController phoneController;
  late TextEditingController passwordController;
  late GlobalKey<FormState> _formKey;
  bool isEmployee = false;

  @override
  void initState() {
    super.initState();
    phoneController = TextEditingController();
    passwordController = TextEditingController();
    _formKey = GlobalKey<FormState>();
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 500 : double.infinity,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  child: Padding(
                    padding: SizeConfig.paddingSymmetric,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const AppSpacer(heightRatio: 3),
                          AuthHeader(
                                title: LocaleKeys.auth_login.tr(),
                                subtitle: LocaleKeys.auth_login_subtitle.tr(),
                              )
                              .animate()
                              .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                              .slideY(begin: -0.2, end: 0, duration: 700.ms),
                          const AppSpacer(heightRatio: 2),
                          Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).primaryColor.withValues(alpha: 0.3),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  spacing: 8.sp,
                                  children: [
                                    Expanded(
                                      child: RoleItem(
                                        title: LocaleKeys.auth_customer.tr(),
                                        selected: !isEmployee,
                                        onTap:
                                            () => setState(
                                              () => isEmployee = false,
                                            ),
                                      ),
                                    ),
                                    Expanded(
                                      child: RoleItem(
                                        title: LocaleKeys.auth_employee.tr(),
                                        selected: isEmployee,
                                        onTap:
                                            () => setState(
                                              () => isEmployee = true,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              .animate()
                              .fadeIn(duration: 500.ms)
                              .slideY(
                                begin: 0.1,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                          const AppSpacer(heightRatio: 2),
                          TextFormField(
                                style: TextStyles.medium16,
                                controller: phoneController,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                validator:
                                    (String? value) =>
                                        Validator.defaultValidator(value),
                                onTapUpOutside:
                                    (_) => FocusScope.of(context).unfocus(),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.phone, size: 16),
                                  labelText:
                                      isEmployee
                                          ? LocaleKeys.auth_email_or_code.tr()
                                          : LocaleKeys.auth_email_or_phone.tr(),
                                ),
                              )
                              .animate()
                              .fadeIn(delay: 300.ms, duration: 600.ms)
                              .slideX(
                                begin: -0.1,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                          const AppSpacer(heightRatio: 1),
                          PasswordTextFormField(
                                lable: LocaleKeys.auth_password.tr(),
                                controller: passwordController,
                                validator:
                                    (String? value) =>
                                        Validator.password(value),
                              )
                              .animate()
                              .fadeIn(delay: 500.ms, duration: 600.ms)
                              .slideX(
                                begin: 0.1,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                          const AppSpacer(heightRatio: 2),
                          BlocProvider(
                            create: (context) => sl<LoginCubit>(),
                            child: Builder(
                              builder: (context) {
                                return CubitLoadingButton<
                                      LoginCubit,
                                      LoginState,
                                      LoginLoadingState
                                    >(
                                      title: LocaleKeys.auth_login.tr(),
                                      onTap: () {
                                        if (_formKey.currentState!.validate()) {
                                          context.read<LoginCubit>().login(
                                            phoneController.text,
                                            passwordController.text,
                                            isEmployee: isEmployee,
                                          );
                                        }
                                      },
                                    )
                                    .animate()
                                    .fadeIn(delay: 800.ms, duration: 600.ms)
                                    .scale(
                                      begin: const Offset(0.9, 0.9),
                                      end: const Offset(1, 1),
                                      curve: Curves.easeOutBack,
                                    );
                              },
                            ),
                          ),
                          const AppSpacer(heightRatio: 2),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
