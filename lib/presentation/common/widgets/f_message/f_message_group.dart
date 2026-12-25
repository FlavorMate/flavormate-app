import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flavormate/presentation/common/widgets/f_circle_avatar.dart';
import 'package:flavormate/presentation/common/widgets/f_message/f_message.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_ui/material_ui.dart';

class FMessageGroup extends StatelessWidget {
  final AccountDto account;
  final List<FMessage> messages;

  const FMessageGroup({
    super.key,
    required this.account,
    required this.messages,
  });

  static BorderRadius getRadius({
    required bool isFirst,
    required bool isLast,
  }) => .only(
    topLeft: .circular(isFirst ? 24 : 4),
    topRight: const .circular(24),
    bottomLeft: .circular(isLast ? 24 : 4),
    bottomRight: const .circular(24),
  );

  @override
  Widget build(BuildContext context) {
    final widgets = List.generate(messages.length, (index) {
      final isFirst = index == 0;
      final isLast = index == messages.length - 1;
      final item = messages[index];

      return ClipRRect(
        borderRadius: getRadius(isFirst: isFirst, isLast: isLast),
        child: item,
      );
    });

    return Row(
      crossAxisAlignment: .end,
      spacing: PADDING / 2,
      children: [
        FCircleAvatar(
          account: account,
          radius: 25,
          onTap: () => context.routes.accountsItem(account.id),
        ),
        Expanded(
          child: Column(
            spacing: 2,
            crossAxisAlignment: .start,
            children: [
              FText(
                account.displayName,
                style: .bodyMedium,
                fontWeight: .w500,
                color: .primary,
              ),

              ...widgets,
            ],
          ),
        ),
      ],
    );
  }
}
