import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/data/models/shared/models/account_create_form.dart';
import 'package:flavormate/data/models/shared/models/api_error.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/presentation/common/dialogs/f_alert_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AdministrationAccountManagementNewAccountDialog extends StatefulWidget {
  final Future<ApiResponse<void>> Function(AccountCreateForm) onSubmit;

  const AdministrationAccountManagementNewAccountDialog({
    super.key,
    required this.onSubmit,
  });

  /// Stays open until [onSubmit] succeeds, so that the input isn't lost. Returns
  /// true if the account was created.
  static Future<bool?> openDialog(
    BuildContext context, {
    required Future<ApiResponse<void>> Function(AccountCreateForm) onSubmit,
  }) async {
    return await openAlertDialog(
      context,
      dialog: AdministrationAccountManagementNewAccountDialog(
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<StatefulWidget> createState() =>
      _AdministrationAccountManagementNewAccountDialogState();
}

class _AdministrationAccountManagementNewAccountDialogState
    extends State<AdministrationAccountManagementNewAccountDialog>
    with FProgressMixin {
  final _displayNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  String? _error;

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FAlertDialog(
      title: context
          .l10n
          .administration_account_management_new_account_dialog__title,
      scrollable: true,
      submit: apply,
      isRunning: isRunning('save'),
      child: Form(
        key: _formKey,
        child: Column(
          spacing: PADDING,
          children: [
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: context.colorScheme.error),
              ),
            FTextFormField(
              controller: _displayNameController,
              label: context
                  .l10n
                  .administration_account_management_new_account_dialog__display_name,
              validators: (value) {
                if (UValidator.isEmpty(value)) {
                  return context.l10n.validator__is_empty;
                }
                return null;
              },
            ),
            FTextFormField(
              controller: _usernameController,
              label: context
                  .l10n
                  .administration_account_management_new_account_dialog__username,
              validators: (value) {
                if (UValidator.isEmpty(value)) {
                  return context.l10n.validator__is_empty;
                }
                return null;
              },
            ),
            FTextFormField(
              controller: _passwordController,
              label: context
                  .l10n
                  .administration_account_management_new_account_dialog__password,
              obscureText: true,
              validators: (value) {
                if (UValidator.isEmpty(value)) {
                  return context.l10n.validator__is_empty;
                }
                if (!UValidator.isSecure(value!)) {
                  return context.l10n.validator__is_secure;
                }
                return null;
              },
            ),
            FTextFormField(
              controller: _emailController,
              label: context
                  .l10n
                  .administration_account_management_new_account_dialog__email,
              validators: (value) {
                if (UValidator.isEmpty(value)) {
                  return context.l10n.validator__is_empty;
                }

                if (!UValidator.isMail(value!)) {
                  return context.l10n.validator__is_email;
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> apply() async {
    if (!_formKey.currentState!.validate()) return;

    final response = await runWithProgress(
      'save',
      () => widget.onSubmit(
        AccountCreateForm(
          displayName: _displayNameController.text,
          username: _usernameController.text,
          password: _passwordController.text,
          email: _emailController.text.trim(),
        ),
      ),
    );

    if (!mounted || response == null) return;

    if (response.hasError) {
      setState(() => _error = _getErrorMessage(response.error!));
    } else {
      context.pop(true);
    }
  }

  String _getErrorMessage(ApiError error) => switch (error.code) {
    ApiErrorCode.accountExists =>
      context
          .l10n
          .administration_account_management_new_account_dialog__account_exists,
    _ => context.l10n.recipes_item_page__create_failure,
  };
}
