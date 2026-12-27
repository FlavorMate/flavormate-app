import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/utils/u_double.dart';
import 'package:material_ui/material_ui.dart';

abstract class UValidator {
  static bool isEmpty(String? input) {
    return EString.isEmpty(input);
  }

  /// The same rules as on the server. Spaces around the address are allowed, as
  /// keyboards add them. Remove them before sending it.
  static bool isMail(String input) {
    final address = input.trim();
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@"
      r'[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?'
      r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
    );

    return address.length <= 254 && emailRegex.hasMatch(address);
  }

  static bool isEqual(String input, String compare) {
    return input == compare;
  }

  /// The same rules as on the server.
  static bool isSecure(String input) {
    return input.length >= 8 &&
        input.contains(RegExp('[a-z]')) &&
        input.contains(RegExp('[A-Z]')) &&
        input.contains(RegExp('[0-9]')) &&
        input.contains(RegExp('[^a-zA-Z0-9_]'));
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
