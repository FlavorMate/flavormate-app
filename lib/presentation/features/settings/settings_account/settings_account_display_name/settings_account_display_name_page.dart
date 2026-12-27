import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/data/models/features/accounts/account_update_dto.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_page_introduction.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_responsive.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAccountDisplayNamePage extends ConsumerStatefulWidget {
  const SettingsAccountDisplayNamePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SettingsAccountDisplayNamePageState();

  PRestAccountsSelfProvider get provider => pRestAccountsSelfProvider;
}

class _SettingsAccountDisplayNamePageState
    extends ConsumerState<SettingsAccountDisplayNamePage>
    with FProgressMixin {
  final _scrollController = ScrollController();

  late final _nameController = TextEditingController(
    text: ref.read(widget.provider).value?.displayName,
  );

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the account loaded while the page is open
    ref.listen(widget.provider, (_, _) {});

    return Scaffold(
      appBar: FAppBar(
        title: context.l10n.settings_account_display_name_page__title,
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
                icon: Symbols.badge_rounded,
                description: context
                    .l10n
                    .settings_account_display_name_page__description,
              ),

              const SizedBox.shrink(),

              Form(
                key: _formKey,
                child: FTextFormField(
                  controller: _nameController,
                  label: context
                      .l10n
                      .settings_account_display_name_page__display_name,
                  autocorrect: false,
                  validators: (input) =>
                      UValidatorPresets.isNotEmpty(context, input),
                  onFieldSubmitted: (_) => updateValue(),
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

    final name = _nameController.text.trim();
    _nameController.text = name;

    final result = await runWithProgress(
      'save',
      () => ref
          .read(widget.provider.notifier)
          .putAccountsId(AccountUpdateDto(displayName: name)),
    );

    if (!mounted || result == null) return;

    if (result.hasError) {
      context.showErrorSnackBar(context.l10n.common__save_on_error);
    } else {
      context.showTextSnackBar(
        context.l10n.settings_account_display_name_page__success,
      );
      context.pop();
    }
  }
}
