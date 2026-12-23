import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/presentation/common/dialogs/f_alert_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class EditBookDialog extends StatefulWidget {
  final String label;

  const EditBookDialog({super.key, required this.label});

  @override
  State<StatefulWidget> createState() => _EditBookDialogState();

  static Future<String?> openDialog(
    BuildContext context, {
    required String label,
  }) async {
    return await openAlertDialog(context, dialog: EditBookDialog(label: label));
  }
}

class _EditBookDialogState extends State<EditBookDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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
      child: Form(
        key: _formKey,
        child: FTextFormField(
          controller: _controller,
          label: context.l10n.edit_book_dialog__name,
          validators: (input) => UValidatorPresets.isNotEmpty(context, input),
        ),
      ),
    );
  }

  void submit() {
    if (!_formKey.currentState!.validate()) return;
    context.pop(_controller.text);
  }
}
