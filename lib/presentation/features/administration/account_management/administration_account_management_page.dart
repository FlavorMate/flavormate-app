import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/order_by_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_date_time.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/core/utils/avatar_utils.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/data/repositories/features/admin/p_rest_admin_accounts.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_order_mixin.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_2d_table.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_circle_avatar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_lazy_table.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_state.dart';
import 'package:flavormate/presentation/common/widgets/f_status_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:flavormate/presentation/features/administration/account_management/dialogs/administration_account_management_actions_dialog.dart';
import 'package:flavormate/presentation/features/administration/account_management/dialogs/administration_account_management_new_account_dialog.dart';
import 'package:flavormate/presentation/features/administration/account_management/dialogs/administration_account_management_password_dialog.dart';
import 'package:flavormate/presentation/features/administration/account_management/dialogs/administration_account_management_roles_dialog.dart';
import 'package:flavormate/presentation/features/administration/account_management/enums/administration_account_management_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AdministrationAccountManagementPage extends ConsumerStatefulWidget {
  const AdministrationAccountManagementPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AccountManagementPageState();

  String get pageProviderId =>
      PageableState.administrationAccountManagement.name;

  PPageableStateProvider get pageProvider =>
      pPageableStateProvider(pageProviderId);
}

class _AccountManagementPageState
    extends ConsumerState<AdministrationAccountManagementPage>
    with FOrderMixin<AdministrationAccountManagementPage>, FProgressMixin {
  final _scrollController = ScrollController();

  PRestAdminAccountsProvider get provider => pRestAdminAccountsProvider(
    pageProviderId: widget.pageProviderId,
    orderBy: orderBy,
    orderDirection: orderDirection,
  );

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final self = ref.watch(pRestAccountsSelfProvider).requireValue;

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.administration_account_management_page__title,
        actions: [
          FSymbolButton(
            onPressed: handleFilterDialog,
            label: context.l10n.btn_filter,
            icon: const Icon(Symbols.filter_alt_rounded),
          ),
        ],
      ),
      floatingActionButton: M3EFab(
        size: .regular,
        onPressed: createAccount,
        tooltip: context.l10n.btn_add,
        icon: const Icon(Symbols.add_rounded),
      ),
      body: SafeArea(
        child: FProviderState(
          provider: provider,
          // This state should never happen
          onEmpty: const FEmptyMessage(
            title: '',
            icon: IconConstants.emptyIcon,
          ),
          onError: FEmptyMessage(
            title:
                context.l10n.administration_account_management_page__on_error,
            icon: IconConstants.errorIcon,
          ),
          child: FLazyTable<AccountFullDto>(
            key: orderKey,
            provider: provider,
            pageProvider: widget.pageProvider,
            scrollController: _scrollController,
            rowHeight: 64,
            pinnedHeader: true,
            pinnedColumn: true,
            columns: [
              FExpressiveTableColumn(
                flex: 1,
                minWidth: 192,
                header: Text(
                  context.l10n.administration_account_management_page__username,
                ),
                cellBuilder: (context, item, rowIndex) => Text(
                  '@${item.username}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FExpressiveTableColumn(
                fixedWidth: 64,
                header: const Center(child: Icon(Symbols.person_rounded)),
                cellBuilder: (context, item, rowIndex) => FProgressIcon(
                  isRunning: isRunning(item.id),
                  icon: FCircleAvatar(
                    account: item,
                    radius: 32 - 16,
                  ),
                ),
              ),
              FExpressiveTableColumn(
                fixedWidth: 192,
                header: Text(
                  context
                      .l10n
                      .administration_account_management_page__display_name,
                ),
                cellBuilder: (context, item, rowIndex) => Text(
                  item.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FExpressiveTableColumn(
                fixedWidth: 192,
                header: Text(
                  context.l10n.administration_account_management_page__e_mail,
                ),
                cellBuilder: (context, item, rowIndex) => Text(
                  item.email,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FExpressiveTableColumn(
                fixedWidth: 128,
                alignment: .center,
                header: Text(
                  context
                      .l10n
                      .administration_account_management_page__account_enabled,
                ),
                cellBuilder: (context, item, rowIndex) =>
                    FStatusIcon(active: item.enabled),
              ),
              FExpressiveTableColumn(
                fixedWidth: 128,
                alignment: .center,
                header: Text(
                  context
                      .l10n
                      .administration_account_management_page__account_verified,
                ),
                cellBuilder: (context, item, rowIndex) =>
                    FStatusIcon(active: item.verified),
              ),
              FExpressiveTableColumn(
                fixedWidth: 192,
                header: Text(
                  context
                      .l10n
                      .administration_account_management_page__registration_date,
                ),
                cellBuilder: (context, item, rowIndex) => FText(
                  item.createdOn.formatter.date.yyyyMMdd(context),
                  style: .bodyMedium,
                  maxLines: 2,
                  fontFamily: .monospace,
                ),
              ),
              FExpressiveTableColumn(
                fixedWidth: 192,
                header: Text(
                  context
                      .l10n
                      .administration_account_management_page__last_activity,
                ),
                cellBuilder: (context, item, rowIndex) => FText(
                  item.lastActivity?.formatter.dateTime.yyMMddHHmm(context) ??
                      '-',
                  style: .bodyMedium,
                  maxLines: 2,
                  fontFamily: .monospace,
                ),
              ),
            ],
            onRowTap: (index, item) => showOptions(item, item.id == self.id),
          ),
        ),
      ),
    );
  }

  void showOptions(AccountFullDto account, bool isCurrent) async {
    final result =
        await AdministrationAccountManagementActionsDialog.openDialog(
          context,
          account: account,
          isCurrent: isCurrent,
        );

    if (!mounted || result == null) return;

    switch (result) {
      case .Open:
        await openAccount(account);
        break;
      case .Avatar:
        if (account.avatar != null) {
          context.showFullscreenImage(
            urls: [account.avatar!.url(.Original)],
            index: 0,
          );
        }
        break;
      case .AvatarChange:
        await changeAvatar(account);
        break;
      case AdministrationAccountManagementActions.Enable:
        await setActiveState(account, enabled: !account.enabled);
        break;
      case AdministrationAccountManagementActions.ResetPassword:
        await setPassword(account);
        break;
      case AdministrationAccountManagementActions.Roles:
        await setRoles(account, isCurrent: isCurrent);
        break;
      case AdministrationAccountManagementActions.Delete:
        await deleteAccount(account);
        break;
    }

    resetLazyList(() => ref.read(widget.pageProvider.notifier).reset());
  }

  Future<void> deleteAccount(AccountFullDto account) async {
    final confirmation = await openConfirmDialog(
      context,
      title: context
          .l10n
          .administration_account_management_page__delete_account_title,
      content: context
          .l10n
          .administration_account_management_page__delete_account_hint_1,
    );

    if (confirmation != true || !mounted) return;

    final result = await runWithProgress(
      account.id,
      () => ref.read(provider.notifier).deleteAccount(account.id),
    );

    if (!mounted || result == null) return;
    if (result.hasError) {
      context.showErrorSnackBar(
        context
            .l10n
            .administration_account_management_page__delete_account_failure,
      );
    } else {
      context.showTextSnackBar(
        context
            .l10n
            .administration_account_management_page__delete_account_success,
      );
    }
  }

  Future<void> setPassword(AccountFullDto account) async {
    final newPassword =
        await AdministrationAccountManagementPasswordDialog.openDialog(context);

    if (EString.isEmpty(newPassword) || !mounted) return;

    final result = await runWithProgress(
      account.id,
      () => ref.read(provider.notifier).setPassword(account.id, newPassword!),
    );

    if (!mounted || result == null) return;
    if (result.hasError) {
      context.showErrorSnackBar(
        context.l10n.administration_account_management_page__password_failure,
      );
    } else {
      context.showTextSnackBar(
        context.l10n.administration_account_management_page__password_success,
      );
    }
  }

  Future<void> setActiveState(
    AccountFullDto account, {
    required bool enabled,
  }) async {
    final response = await runWithProgress(
      account.id,
      () => ref
          .read(provider.notifier)
          .setActiveState(account.id, enabled: enabled),
    );

    if (!mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(context.l10n.common__save_on_error);
    } else {
      context.showTextSnackBar(
        enabled
            ? context.l10n
                  .administration_account_management_page__enable_success(
                    account.displayName,
                  )
            : context.l10n
                  .administration_account_management_page__disable_success(
                    account.displayName,
                  ),
      );
    }
  }

  Future<void> setRoles(
    AccountFullDto account, {
    required bool isCurrent,
  }) async {
    final changes = await AdministrationAccountManagementRolesDialog.openDialog(
      context,
      account: account,
      isCurrent: isCurrent,
    );

    if (changes == null || changes.isEmpty || !mounted) return;

    final response = await runWithProgress(
      account.id,
      () => ref.read(provider.notifier).setRoles(account.id, changes),
    );

    if (!mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(context.l10n.common__save_on_error);
    } else {
      context.showTextSnackBar(
        context.l10n.administration_account_management_page__roles_success(
          account.displayName,
        ),
      );
    }
  }

  Future<void> createAccount() async {
    final created =
        await AdministrationAccountManagementNewAccountDialog.openDialog(
          context,
          onSubmit: (form) => ref.read(provider.notifier).createAccount(form),
        );

    if (created != true || !mounted) return;

    context.showTextSnackBar(context.l10n.recipes_item_page__create_success);
  }

  Future<void> openAccount(AccountFullDto account) async {
    await context.routes.accountsItem(account.id);
  }

  Future<void> changeAvatar(AccountFullDto account) async {
    await AvatarUtils.manageAvatar(context, ref, account);

    ref.invalidate(provider);
  }

  void handleSorting(int xIndex) {
    final columnOrderBy = switch (xIndex) {
      0 => OrderBy.Username,
      2 => OrderBy.DisplayName,
      3 => OrderBy.EMail,
      6 => OrderBy.CreatedOn,
      7 => OrderBy.LastActivity,
      _ => null,
    };

    if (columnOrderBy == null) return;

    setState(() {
      orderDirection ??= .Ascending;
      if (orderBy == columnOrderBy) {
        if (orderDirection == .Ascending) {
          orderDirection = .Descending;
        } else {
          orderDirection = .Ascending;
        }
      } else {
        orderBy = columnOrderBy;
        orderDirection = .Ascending;
      }
      resetLazyList(() => ref.read(widget.pageProvider.notifier).reset());
    });
  }

  void handleFilterDialog() async {
    final result = await openFilterDialog();
    if (result != null) {
      resetLazyList(() => ref.read(widget.pageProvider.notifier).reset());
    }
  }

  @override
  List<OrderBy> get allowedFilters => OrderByConstants.adminAccount;

  @override
  OrderBy get defaultOrderBy => OrderBy.Username;
}
