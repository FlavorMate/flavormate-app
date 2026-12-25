import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flavormate/presentation/common/widgets/f_circle_avatar.dart';
import 'package:flavormate/presentation/common/widgets/f_tap_target.dart';
import 'package:flavormate/presentation/features/home/widgets/home_account_dialog.dart';
import 'package:flavormate/presentation/features/home/widgets/search/home_search_bar.dart';
import 'package:material_ui/material_ui.dart';

class HomeAppBar extends StatelessWidget {
  static const _tapMargin = (FTapTarget.size - 40) / 2;

  final AccountFullDto? account;

  const HomeAppBar({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      // floating: true,
      // snap: true,
      automaticallyImplyLeading: false,
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 64,
      titleSpacing: 0,
      title: Padding(
        // The space around the picture reacts to taps, too
        padding: const .only(left: PADDING, right: PADDING - _tapMargin),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          spacing: PADDING - _tapMargin,
          children: [
            // Maybe add a drawer icon later if needed
            // const SizedBox(width: 40),
            const Expanded(
              child: HomeSearchBar(elevation: 0),
            ),

            SizedBox(
              width: FTapTarget.size,
              child: account?.let(
                (it) => FTapTarget(
                  onTap: () => showModal(context, it),
                  child: FCircleAvatar(
                    account: it,
                    onTap: () => showModal(context, it),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showModal(BuildContext context, AccountFullDto account) {
    showGeneralDialog(
      fullscreenDialog: true,
      context: context,
      transitionDuration: FSpring.spatialCalm.duration,
      pageBuilder: (context, _, _) => const HomeAccountDialog(),
      transitionBuilder: (context, anim1, anim2, child) {
        return SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: const Offset(0, 0),
          ).chain(CurveTween(curve: FSpring.spatialCalm)).animate(anim1),
          child: child,
        );
      },
    );
  }
}
