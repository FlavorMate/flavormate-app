import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/utils/u_double.dart';
import 'package:material_ui/material_ui.dart';

abstract class UValidator {
  static bool isEmpty(String? input) {
    return EString.isEmpty(input);
  }

  static bool isMail(String input) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    return emailRegex.hasMatch(input);
  }

  static bool isEqual(String input, String compare) {
    return input == compare;
  }

  static bool isSecure(String input) {
    final passwordRegex = RegExp(
      r'(?=.*[A-Z])(?=.*[!@#.$&*-])(?=.*[0-9])(?=.*[a-z]).{8,}',
    );

    return passwordRegex.hasMatch(input);
  }

  static bool isNumber(String input) {
    return UDouble.tryParse(input) != null;
  }

  static bool isInteger(String input) {
    return int.tryParse(input) != null;
  }

  static bool isHttpUrl(String input) {
    final urlRegex = RegExp(r'^https?://[^\s/$.?#].\S*$');
    return urlRegex.hasMatch(input);
  }
}

abstract class UValidatorPresets {
  static String? isNumberNullable(BuildContext context, String? input) {
    if (EString.isEmpty(input)) return null;

    if (!UValidator.isNumber(input!)) {
      return context.l10n.validator__is_number;
    }

    return null;
  }

  static String? isNotEmpty(BuildContext context, String? input) {
    if (EString.isEmpty(input)) {
      return context.l10n.validator__is_empty;
    }

    return null;
  }

  static String? isNumber(BuildContext context, String? input) {
    if (EString.isEmpty(input)) {
      return context.l10n.validator__is_empty;
    }

    if (!UValidator.isNumber(input!)) {
      return context.l10n.validator__is_number;
    }

    return null;
  }
}
