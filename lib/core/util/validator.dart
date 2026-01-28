import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:easy_localization/easy_localization.dart';

class Validator {
  static String? defaultValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return LocaleKeys.validationMessages_error_filed_required.tr();
    }

    return null;
  }

  static String? name(String? value) {
    if (value != null) {
      value = value.trim();
      if (value.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      }
      if (value.split(' ').length < 3) {
        return LocaleKeys.validationMessages_name_must_trio.tr();
      }
      if (value.length < 3) {
        return LocaleKeys.validationMessages_name_short_input;
      }
    }
    return null;
  }

  static String? registerAddress(String? value) {
    if (value != null) {
      value = value.trim();
      if (value.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      }
      if (value.length < 4) {
        return LocaleKeys.validationMessages_short_address.tr();
      }
    }
    return null;
  }

  static const String urlPattern =
      r'((https?:\/\/)?([a-zA-Z0-9.-]+\.[a-zA-Z]{2,})(:[0-9]{1,5})?(\/\S*)?)';
  static RegExp urlRegex = RegExp(urlPattern);

  static String? text(String? value) {
    if (value != null) {
      value = value.trim();
      if (value.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      } else if (!RegExp('[a-zA-Z]').hasMatch(value)) {
        return LocaleKeys.validationMessages_enter_correct_name.tr();
      }
    }
    return null;
  }

  static String? defaultEmptyValidator(String? value) {
    return null;
  }

  static String? email(String? value) {
    if (value != null) {
      value = value.trim();
      if (value.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      } else if (!RegExp(
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
      ).hasMatch(value)) {
        return LocaleKeys.validationMessages_error_email_regex.tr();
      }
    } else {
      return LocaleKeys.validationMessages_error_filed_required.tr();
    }
    return null;
  }

  static String? password(String? value) {
    if (value != null) {
      value = value.trim();
      if (value.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      }
      if (value.length < 6) {
        return LocaleKeys.validationMessages_error_password_validation.tr();
      }
    }
    return null;
  }

  static String? confirmPassword(String? confirmPassword, String? password) {
    if (confirmPassword != null) {
      confirmPassword = confirmPassword.trim();
      if (confirmPassword.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      } else if (confirmPassword != password) {
        return LocaleKeys.validationMessages_error_wrong_password_confirm.tr();
      }
    } else {
      return LocaleKeys.validationMessages_error_filed_required.tr();
    }
    return null;
  }

  static String? numbers(String? value) {
    if (value != null) {
      value = value.trim();
      if (value.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      }
      if (value.startsWith('+')) {
        value = value.replaceFirst(r'+', '');
      }
      final int? number = int.tryParse(value);
      if (number == null) {
        return LocaleKeys.validationMessages_error_wrong_input.tr();
      }
    } else {
      return LocaleKeys.validationMessages_error_filed_required.tr();
    }
    return null;
  }

  static String? saudiPhone(String? value) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.validationMessages_error_filed_required.tr();
    }

    final normalizedValue = value
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');

    final regExp = RegExp(r'^05[0-9]{8}$');

    if (!regExp.hasMatch(normalizedValue)) {
      return LocaleKeys.validationMessages_invalid_phone.tr();
    }

    return null;
  }

  static String? positiveNumbers(String? value) {
    if (value != null) {
      value = value.trim();
      if (value.isEmpty) {
        return LocaleKeys.validationMessages_error_filed_required.tr();
      }
      if (value.startsWith('+')) {
        value = value.replaceFirst(r'+', '');
      }
      final double? number = double.tryParse(value);
      if (number == null) {
        return LocaleKeys.validationMessages_error_wrong_input.tr();
      }
      if (number <= 0) {
        return LocaleKeys.validationMessages_error_must_be_positive.tr();
      }
    } else {
      return LocaleKeys.validationMessages_error_filed_required.tr();
    }
    return null;
  }
}
