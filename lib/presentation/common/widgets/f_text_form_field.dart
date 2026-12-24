import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FTextFormField extends StatefulWidget {
  final String? label;
  final TextEditingController controller;
  final Widget? suffix;
  final Widget? prefix;
  final String? Function(String?)? validators;
  final TextInputType? keyboardType;
  final int? maxLines;

  /// For longer texts. Set [maxLines] to null to let the field grow.
  final int? minLines;
  final bool readOnly;
  final Function(String)? onChanged;
  final Function(PointerDownEvent)? onTapOutside;
  final Function(String)? onFieldSubmitted;

  /// Replaces the default, which removes the focus when the text is submitted.
  final VoidCallback? onEditingComplete;
  final VoidCallback? clear;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool autocorrect;
  final Iterable<String>? autofillHints;

  /// For passwords. They can be shown with a button.
  final bool obscureText;
  final bool expands;

  const FTextFormField({
    super.key,
    required this.controller,
    this.onChanged,
    this.onTapOutside,
    this.onFieldSubmitted,
    this.onEditingComplete,
    this.label,
    this.suffix,
    this.prefix,
    this.validators,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.clear,
    this.autocorrect = true,
    this.autofillHints,
    this.obscureText = false,
    this.expands = false,
  });

  @override
  State<FTextFormField> createState() => _FTextFormFieldState();
}

class _FTextFormFieldState extends State<FTextFormField> {
  final focusNode = FocusNode();

  /// Only for passwords.
  bool _obscured = true;

  FocusNode get activeFocusNode => widget.focusNode ?? focusNode;

  void update() => setState(() {});

  @override
  void initState() {
    activeFocusNode.addListener(update);
    widget.controller.addListener(update);

    super.initState();
  }

  @override
  void dispose() {
    activeFocusNode.removeListener(update);
    widget.controller.removeListener(update);
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showClear =
        activeFocusNode.hasFocus && widget.controller.text.isNotEmpty;

    final suffix = widget.obscureText
        ? FSymbolButton(
            onPressed: () => setState(() => _obscured = !_obscured),
            label: _obscured
                ? context.l10n.f_text_form_field__show_password
                : context.l10n.f_text_form_field__hide_password,
            icon: Icon(
              _obscured
                  ? Symbols.visibility_rounded
                  : Symbols.visibility_off_rounded,
            ),
          )
        : showClear
        ? widget.suffix ?? _ClearButton(clear: clearField)
        : null;

    return TextFormField(
      focusNode: widget.focusNode ?? focusNode,
      autofocus: widget.autofocus,
      controller: widget.controller,
      // Keyboards must not learn a password that is shown
      autocorrect: widget.autocorrect && !widget.obscureText,
      enableSuggestions: !widget.obscureText,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        errorMaxLines: 5,
        label: widget.label != null ? Text(widget.label!) : null,
        alignLabelWithHint: widget.minLines != null,
        suffixIcon: suffix,
        prefixIcon: widget.prefix,
      ),
      autofillHints: widget.autofillHints,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      expands: widget.expands,
      validator: widget.validators,
      // Removes an error as soon as it is corrected
      autovalidateMode: .onUserInteractionIfError,
      keyboardType: widget.keyboardType,
      readOnly: widget.readOnly,
      enabled: !widget.readOnly,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onTapOutside: widget.onTapOutside,
      obscureText: widget.obscureText && _obscured,
      textAlignVertical: TextAlignVertical.top,
    );
  }

  void clearField() {
    widget.clear?.call();
    widget.controller.clear();
  }
}

class _ClearButton extends StatelessWidget {
  final VoidCallback clear;

  const _ClearButton({required this.clear});

  @override
  Widget build(BuildContext context) {
    // The button is only there while the text field has the focus, so it must not
    // take it
    return ExcludeFocus(
      child: FSymbolButton(
        onPressed: clear,
        label: context.l10n.btn_clear,
        icon: const Icon(Symbols.close_rounded),
      ),
    );
  }
}
