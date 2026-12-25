import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flavormate/data/models/shared/enums/account_role.dart';
import 'package:flavormate/presentation/common/dialogs/f_alert_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_group.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_icon.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AdministrationAccountManagementRolesDialog extends StatefulWidget {
  final AccountFullDto account;
  final bool isCurrent;

  const AdministrationAccountManagementRolesDialog({
    super.key,
    required this.account,
    required this.isCurrent,
  });

  /// Returns only the roles that were changed, with whether the account should have
  /// them.
  static Future<Map<AccountRole, bool>?> openDialog(
    BuildContext context, {
    required AccountFullDto account,
    required bool isCurrent,
  }) async {
    return await openAlertDialog<Map<AccountRole, bool>>(
      context,
      dialog: AdministrationAccountManagementRolesDialog(
        account: account,
        isCurrent: isCurrent,
      ),
    );
  }

  @override
  State<StatefulWidget> createState() =>
      _AdministrationAccountManagementRolesDialogState();
}

class _AdministrationAccountManagementRolesDialogState
    extends State<AdministrationAccountManagementRolesDialog> {
  late final _roles = {
    for (final role in AccountRole.values) role: widget.account.hasRole(role),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return FAlertDialog(
      title: l10n.administration_account_management_roles_dialog__title,
      submit: apply,
      child: FTileGroup(
        items: [
          buildRole(
            .Admin,
            icon: Symbols.shield_person_rounded,
            label: l10n.administration_account_management_roles_dialog__admin,
            hint: widget.isCurrent
                ? l10n.administration_account_management_roles_dialog__admin_own
                : l10n.administration_account_management_roles_dialog__admin_hint,
            // Otherwise admins could lock themselves out of this page
            disabled: widget.isCurrent,
          ),
          buildRole(
            .Import,
            icon: Symbols.cloud_upload_rounded,
            label: l10n.administration_account_management_roles_dialog__import,
            hint: l10n
                .administration_account_management_roles_dialog__import_hint,
          ),
          buildRole(
            .Export,
            icon: Symbols.cloud_download_rounded,
            label: l10n.administration_account_management_roles_dialog__export,
            hint: l10n
                .administration_account_management_roles_dialog__export_hint,
          ),
        ],
      ),
    );
  }

  FTile buildRole(
    AccountRole role, {
    required IconData icon,
    required String label,
    required String hint,
    bool disabled = false,
  }) {
    return FTile(
      label: label,
      subLabel: hint,
      leading: FTileIcon(icon: icon),
      trailing: Checkbox(
        value: _roles[role],
        semanticLabel: label,
        onChanged: disabled ? null : (_) => toggle(role),
      ),
      disabled: disabled,
      onTap: () => toggle(role),
    );
  }

  void toggle(AccountRole role) =>
      setState(() => _roles[role] = !_roles[role]!);

  void apply() {
    context.pop({
      for (final MapEntry(key: role, value: assigned) in _roles.entries)
        if (assigned != widget.account.hasRole(role)) role: assigned,
    });
  }
}
