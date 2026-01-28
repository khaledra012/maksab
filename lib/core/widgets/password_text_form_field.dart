import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:flutter/material.dart';

import '../util/validator.dart';

class PasswordTextFormField extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String? value)? validator;
  final String? lable;
  const PasswordTextFormField({
    super.key,
    this.validator,
    required this.controller,
    this.lable,
  });

  @override
  State<PasswordTextFormField> createState() => _PasswordTextFormFieldState();
}

class _PasswordTextFormFieldState extends State<PasswordTextFormField> {
  bool isObscure = true;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: isObscure,
      validator:
          (String? value) =>
              widget.validator != null
                  ? widget.validator!(value)
                  : Validator.password(value),
      onTapOutside: (PointerDownEvent event) {
        FocusScope.of(context).unfocus();
      },
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: widget.controller,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock, size: 16),
        labelText: widget.lable ?? LocaleKeys.auth_password.tr(),
        suffixIcon: IconButton(
          onPressed: () => setState(() => isObscure = !isObscure),
          icon: Icon(isObscure ? Icons.visibility_off : Icons.visibility),
        ),
      ),
    );
  }
}
