import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/data/models/features/accounts/account_update_dto.dart';
import 'package:flavormate/data/models/shared/models/api_error.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_page_introduction.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_responsive.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAccountEmailPage extends ConsumerStatefulWidget {
  const SettingsAccountEmailPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SettingsAccountEmailPageState();

  PRestAccountsSelfProvider get provider => pRestAccountsSelfProvider;
}

class _SettingsAccountEmailPageState
    extends ConsumerState<SettingsAccountEmailPage>
    with FProgressMixin {
  final _scrollController = ScrollController();

  final _newMail1Controller = TextEditingController();
  final _newMail2Controller = TextEditingController();
  final _passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _scrollController.dispose();
    _newMail1Controller.dispose();
    _newMail2Controller.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentEmail = ref.watch(
      widget.provider.select(
        (it) => it.requireValue.email,
      ),
    );

    return Scaffold(
      appBar: FAppBar(
        title: context.l10n.settings_account_email_page__title,
        scrollController: _scrollController,
      ),
      floatingActionButton: M3EFab(
        size: .regular,
        onPressed: updateValue,
        tooltip: context.l10n.btn_save,
        icon: FProgressIcon(
          isRunning: isRunning('save'),
          icon: const Icon(Symbols.save_rounded),
        ),
      ),
      body: SafeArea(
        child: FResponsive(
          controller: _scrollController,
          child: Column(
            spacing: PADDING,
            children: [
              FPageIntroduction(
                shape: ShapeConstants.settings,
                icon: Symbols.mail_rounded,
                description:
                    context.l10n.settings_account_email_page__description,
              ),

              const SizedBox.shrink(),

              Form(
                key: _formKey,
                child: Column(
                  spacing: PADDING,
                  children: [
                    FTextFormField(
                      readOnly: true,
                      controller: TextEditingController.fromValue(
                        .new(text: currentEmail),
                      ),
                      suffix: const SizedBox.shrink(),
                      label: context
                          .l10n
                          .settings_account_email_page__current_email,
                    ),

                    FTextFormField(
                      label:
                          context.l10n.settings_account_email_page__new_email_1,
                      controller: _newMail1Controller,
                      autocorrect: false,
                      keyboardType: TextInputType.emailAddress,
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
                    FTextFormField(
                      controller: _newMail2Controller,
                      label:
                          context.l10n.settings_account_email_page__new_email_2,
                      autocorrect: false,
                      keyboardType: TextInputType.emailAddress,
                      validators: (value) {
                        if (UValidator.isEmpty(value)) {
                          return context.l10n.validator__is_empty;
                        }

                        if (!UValidator.isEqual(
                          value!.trim(),
                          _newMail1Controller.text.trim(),
                        )) {
                          return context.l10n.validator__is_equal;
                        }
                        return null;
                      },
                    ),
                    FTextFormField(
                      controller: _passwordController,
                      label: context.l10n.settings_account_email_page__password,
                      obscureText: true,
                      validators: (value) {
                        if (UValidator.isEmpty(value)) {
                          return context.l10n.validator__is_empty;
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void updateValue() async {
    if (!_formKey.currentState!.validate()) return;

    final result = await runWithProgress(
      'save',
      () => ref
          .read(widget.provider.notifier)
          .putAccountsId(
            AccountUpdateDto(
              email: _newMail1Controller.text.trim(),
              oldPassword: _passwordController.text,
            ),
          ),
    );

    if (!mounted || result == null) return;

    if (!result.hasError) {
      _newMail1Controller.clear();
      _newMail2Controller.clear();
      _passwordController.clear();

      context.showTextSnackBar(
        context.l10n.settings_account_email_page__change_email_success,
      );
    } else {
      context.showErrorSnackBar(getErrorMessage(result.error!));
    }
  }

  String getErrorMessage(ApiError error) => switch (error.code) {
    ApiErrorCode.passwordWrong => context.l10n.common__password_wrong,
    ApiErrorCode.emailTaken =>
      context.l10n.settings_account_email_page__email_taken,
    _ when error.isUnreachable => context.l10n.common__no_connection,
    _ => context.l10n.settings_account_email_page__change_email_failure,
  };
}
