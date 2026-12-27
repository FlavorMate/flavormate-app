import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_date_time.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_circle_avatar.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class FRecipePublished extends StatelessWidget {
  static const double _buttonWidth = 250;
  final AccountDto account;
  final bool readOnly;
  final DateTime createdOn;
  final String? url;
  final int version;

  const FRecipePublished({
    super.key,
    required this.account,
    required this.readOnly,
    required this.createdOn,
    required this.url,
    required this.version,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .max,
      spacing: PADDING,
      children: [
        FText(
          context.l10n.f_recipe_published__title,
          style: FTextStyle.headlineMedium,
          fontWeight: FontWeight.w500,
        ),
        M3EButton.outlined(
          onPressed: readOnly
              ? () {}
              : () => context.routes.accountsItem(account.id),
          decoration: .styleFrom(
            padding: const EdgeInsets.all(PADDING / 1.25),
            minimumSize: const Size(_buttonWidth, 48),
            maximumSize: const Size(_buttonWidth, double.infinity),
          ),
          child: Row(
            spacing: PADDING,
            mainAxisAlignment: .start,
            children: [
              FCircleAvatar(account: account),
              Flexible(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    FText(
                      account.displayName,
                      style: .titleMedium,
                      color: .primary,
                      fontWeight: .bold,
                      maxLines: 1,
                      textOverflow: .ellipsis,
                    ),
                    Text(
                      createdOn.formatter.date.yyyyMMMMdd(context),
                      overflow: .ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (url != null)
          M3EButton.outlined(
            decoration: .styleFrom(
              minimumSize: const Size(_buttonWidth, 48),
              maximumSize: const Size(_buttonWidth, double.infinity),
            ),
            onPressed: () => _openRecipeSource(context),
            child: Text(context.l10n.f_recipe_published__open_original),
          ),
      ],
    );
  }

  void _openRecipeSource(BuildContext context) async {
    final response = await openConfirmDialog(
      context,
      title: context.l10n.f_recipe_published__open_original_warning_title,
      content: context.l10n.f_recipe_published__open_original_warning(url!),
    );

    if (response != true) return;

    launchUrl(Uri.parse(url!), mode: LaunchMode.externalApplication);
  }
}
