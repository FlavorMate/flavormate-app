import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_date_time.dart';
import 'package:flavormate/data/models/core/auth/oidc/oidc_link_dto.dart';
import 'package:flavormate/presentation/common/dialogs/f_alert_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAccountOidcLinkInfoDialog extends StatelessWidget {
  final OidcLinkDto link;

  const SettingsAccountOidcLinkInfoDialog({super.key, required this.link});

  static Future<void> openDialog(
    BuildContext context, {
    required OidcLinkDto link,
  }) async {
    await openAlertDialog(
      context,
      dialog: SettingsAccountOidcLinkInfoDialog(link: link),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FAlertDialog(
      title: context.l10n.settings_account_oidc_link_info_dialog__title,
      negativeLabel: context.l10n.btn_close,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: .circular(16),
          color: context.colorScheme.surfaceContainer,
        ),
        padding: const .all(PADDING),
        child: Column(
          mainAxisSize: .min,
          spacing: PADDING / 2,
          children: [
            _buildRow(
              context.l10n.settings_account_oidc_link_info_dialog__name,
              link.providerName,
            ),
            const M3EDivider(),
            _buildRow(
              context.l10n.settings_account_oidc_link_info_dialog__id,
              link.providerId,
            ),
            const M3EDivider(),
            _buildRow(
              context.l10n.settings_account_oidc_link_info_dialog__host,
              link.host,
            ),
            const M3EDivider(),
            _buildRow(
              context.l10n.settings_account_oidc_link_info_dialog__issuer,
              link.issuer,
            ),
            const M3EDivider(),
            _buildRow(
              context.l10n.settings_account_oidc_link_info_dialog__subject,
              link.subject,
            ),
            const M3EDivider(),
            _buildRow(
              context.l10n.settings_account_oidc_link_info_dialog__user,
              link.name,
            ),
            const M3EDivider(),
            _buildRow(
              context.l10n.settings_account_oidc_link_info_dialog__created_on,
              link.createdOn.formatter.dateTime.yyMMddHHmm(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String key, String value) {
    return Row(
      spacing: PADDING,
      mainAxisAlignment: .spaceBetween,
      children: [
        FText(
          key,
          style: .bodyMedium,
        ),
        Flexible(
          child: FText(
            value,
            style: .bodyMedium,
            fontFamily: .monospace,
            // textOverflow: .ellipsis,
            textAlign: .end,
          ),
        ),
      ],
    );
  }
}
