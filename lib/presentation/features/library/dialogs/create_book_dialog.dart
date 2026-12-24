import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/presentation/common/dialogs/f_alert_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CreateBookDialog extends StatefulWidget {
  final Future<ApiResponse<void>> Function(String label) onSubmit;

  const CreateBookDialog({super.key, required this.onSubmit});

  @override
  State<StatefulWidget> createState() => _CreateBookDialogState();

  /// Stays open until [onSubmit] succeeds, so that the name isn't lost.
  static Future<void> openDialog(
    BuildContext context, {
    required Future<ApiResponse<void>> Function(String label) onSubmit,
  }) async {
    await openAlertDialog<void>(
      context,
      dialog: CreateBookDialog(onSubmit: onSubmit),
    );
  }
}

class _CreateBookDialogState extends State<CreateBookDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _failed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FAlertDialog(
      scrollable: true,
      title: context.l10n.create_book_dialog__title,
      submit: submit,
      child: Form(
        key: _formKey,
        child: Column(
          spacing: PADDING,
          children: [
            if (_failed)
              Text(
                context.l10n.common__save_on_error,
                style: TextStyle(color: context.colorScheme.error),
              ),
            FTextFormField(
              controller: _controller,
              label: context.l10n.create_book_dialog__name,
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

    context.showLoadingDialog();
    final response = await widget.onSubmit(_controller.text);

    if (!mounted) return;
    context.pop();

    if (response.hasError) {
      setState(() => _failed = true);
    } else {
      context.pop();
    }
  }
}
