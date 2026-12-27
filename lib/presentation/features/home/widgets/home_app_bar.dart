import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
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
      automaticallyImplyLeading: false,
      // There is no title
      excludeHeaderSemantics: true,
      backgroundColor: FAppBar.getBackgroundColor(context),
      toolbarHeight: FAppBar.height,
      titleSpacing: 0,
      // The bar is as wide as the page, but its content isn't
      title: Center(
        child: Container(
          constraints: const .new(maxWidth: FBreakpoint.mdValue),
          // The space around the picture reacts to taps, too
          padding: const .only(left: PADDING, right: PADDING - _tapMargin),
          child: Row(
            spacing: PADDING - _tapMargin,
            children: [
              Expanded(
                child: Builder(
                  builder: (context) => HomeSearchBar(
                    isScrolledUnder:
                        context
                            .dependOnInheritedWidgetOfExactType<
                              FlexibleSpaceBarSettings
                            >()
                            ?.isScrolledUnder ??
                        false,
                  ),
                ),
              ),

              SizedBox(
                width: FTapTarget.size,
                child: account?.let(
                  (it) => FTapTarget(
                    onTap: () => HomeAccountDialog.open(context, it),
                    child: FCircleAvatar(
                      account: it,
                      onTap: () => HomeAccountDialog.open(context, it),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
