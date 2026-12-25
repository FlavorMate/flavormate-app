import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/presentation/common/dialogs/f_alert_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_error_text.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class EditBookDialog extends StatefulWidget {
  final String label;
  final Future<ApiResponse<void>> Function(String label) onSubmit;

  const EditBookDialog({
    super.key,
    required this.label,
    required this.onSubmit,
  });

  @override
  State<StatefulWidget> createState() => _EditBookDialogState();

  /// Stays open until [onSubmit] succeeds, so that the name isn't lost. Returns
  /// true if the book was renamed.
  static Future<bool?> openDialog(
    BuildContext context, {
    required String label,
    required Future<ApiResponse<void>> Function(String label) onSubmit,
  }) async {
    return await openAlertDialog(
      context,
      dialog: EditBookDialog(label: label, onSubmit: onSubmit),
    );
  }
}

class _EditBookDialogState extends State<EditBookDialog> with FProgressMixin {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _failed = false;

  @override
  void initState() {
    _controller.text = widget.label;
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FAlertDialog(
      title: context.l10n.edit_book_dialog__title(widget.label),
      submit: submit,
      isRunning: isRunning('save'),
      child: Form(
        key: _formKey,
        child: Column(
          spacing: PADDING,
          children: [
            if (_failed)
              FErrorText(context.l10n.library_item_page__edit_book_failure),
            FTextFormField(
              controller: _controller,
              label: context.l10n.edit_book_dialog__name,
              validators: (input) =>
                  UValidatorPresets.isNotEmpty(context, input),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_controller.text == widget.label) return context.pop();

    final response = await runWithProgress(
      'save',
      () => widget.onSubmit(_controller.text),
    );

    if (!mounted || response == null) return;

    if (response.hasError) {
      setState(() => _failed = true);
    } else {
      context.pop(true);
    }
  }
}
