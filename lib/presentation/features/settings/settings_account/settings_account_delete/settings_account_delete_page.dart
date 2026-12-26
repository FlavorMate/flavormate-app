import 'package:flavormate/core/auth/providers/p_auth.dart';
import 'package:flavormate/core/config/features/p_feature_export.dart';
import 'package:flavormate/core/config/features/p_feature_story.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/data/models/shared/models/api_error.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_page_introduction.dart';
import 'package:flavormate/presentation/common/widgets/f_responsive.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_group.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAccountDeletePage extends ConsumerStatefulWidget {
  const SettingsAccountDeletePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SettingsAccountDeletePageState();

  PRestAccountsSelfProvider get provider => pRestAccountsSelfProvider;
}

class _SettingsAccountDeletePageState
    extends ConsumerState<SettingsAccountDeletePage> {
  final _scrollController = ScrollController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  /// Whether the server rejected the password.
  bool _passwordWrong = false;

  /// Why the account couldn't be deleted, except for a wrong password.
  String? _error;

  @override
  void dispose() {
    _scrollController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canExport = ref.watch(
      widget.provider.select((it) => it.value?.canExport ?? false),
    );
    final exportEnabled = ref.watch(pFeatureExportProvider);
    final storiesEnabled = ref.watch(pFeatureStoryProvider);

    return Scaffold(
      appBar: FAppBar(
        title: context.l10n.settings_account_delete_page__title,
        scrollController: _scrollController,
      ),
      body: SafeArea(
        child: FResponsive(
          controller: _scrollController,
          child: Column(
            spacing: PADDING,
            children: [
              FPageIntroduction(
                shape: ShapeConstants.settings,
                icon: Symbols.person_remove_rounded,
                description:
                    context.l10n.settings_account_delete_page__description,
              ),
              FTileGroup(
                title: context.l10n.settings_account_delete_page__content,
                items: [
                  FTile(
                    label: context.l10n.settings_account_delete_page__recipes,
                    subLabel:
                        context.l10n.settings_account_delete_page__recipes_hint,
                    leading: const FTileIcon(icon: Symbols.cake_rounded),
                    onTap: null,
                  ),
                  FTile(
                    label: context.l10n.settings_account_delete_page__books,
                    leading: const FTileIcon(icon: Symbols.book_rounded),
                    onTap: null,
                  ),
                  if (storiesEnabled)
                    FTile(
                      label: context.l10n.settings_account_delete_page__stories,
                      leading: const FTileIcon(
                        icon: Symbols.web_stories_rounded,
                      ),
                      onTap: null,
                    ),
                ],
              ),
              if (canExport && exportEnabled)
                FTileGroup(
                  items: [
                    FTile(
                      label: context.l10n.settings_account_delete_page__export,
                      subLabel: context
                          .l10n
                          .settings_account_delete_page__export_hint,
                      leading: const FTileIcon(
                        icon: Symbols.cloud_download_rounded,
                      ),
                      onTap: () => context.routes.recipeExport(),
                    ),
                  ],
                ),
              Form(
                key: _formKey,
                child: FTextFormField(
                  controller: _passwordController,
                  label: context.l10n.settings_account_delete_page__password,
                  obscureText: true,
                  onChanged: (_) => _resetErrors(),
                  clear: _resetErrors,
                  validators: (input) {
                    if (UValidator.isEmpty(input)) {
                      return context.l10n.validator__is_empty;
                    }
                    if (_passwordWrong) {
                      return context.l10n.common__password_wrong;
                    }
                    return null;
                  },
                ),
              ),
              if (_error != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.error,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: M3EButton(
                  onPressed: deleteAccount,
                  decoration: .styleFrom(
                    minimumSize: const .new(double.infinity, 48),
                    backgroundColor: context.colorScheme.error,
                    foregroundColor: context.colorScheme.onError,
                  ),
                  child: Text(
                    context.l10n.settings_account_delete_page__submit,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _resetErrors() {
    if (!_passwordWrong && _error == null) return;
    setState(() {
      _passwordWrong = false;
      _error = null;
    });
    // Removes the message below the field
    _formKey.currentState!.validate();
  }

  void deleteAccount() async {
    _resetErrors();
    if (!_formKey.currentState!.validate()) return;

    // The page is gone after logging out
    final messenger = ScaffoldMessenger.of(context);
    final success = context.l10n.settings_account_delete_page__success;
    final width = context.snackBarWidth;

    context.showLoadingDialog();

    final response = await ref
        .read(widget.provider.notifier)
        .deleteAccount(_passwordController.text);

    if (!mounted) return;
    context.pop();

    if (!response.hasError) {
      await ref.read(pAuthProvider.notifier).endSession();
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(width: width, clipBehavior: .none, content: Text(success)),
        );
      return;
    }

    setState(() {
      _passwordWrong = response.error!.code == ApiErrorCode.passwordWrong;
      _error = _passwordWrong ? null : getErrorMessage(response.error!);
    });
    _formKey.currentState!.validate();
  }

  String getErrorMessage(ApiError error) => switch (error.code) {
    ApiErrorCode.lastAdmin =>
      context.l10n.settings_account_delete_page__last_admin,
    _ when error.isUnreachable => context.l10n.common__no_connection,
    _ => context.l10n.settings_account_delete_page__failure,
  };
}
