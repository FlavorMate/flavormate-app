import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flavormate/core/utils/u_font.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class FAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showHome;
  final bool automaticallyImplyLeading;
  final bool enableScrollColor;

  /// Shows a button for closing instead of the one for going back.
  final bool isDialog;

  final ScrollController? scrollController;

  MouseCursor get _cursor =>
      scrollController != null ? SystemMouseCursors.click : .defer;

  const FAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showHome = true,
    this.automaticallyImplyLeading = true,
    this.enableScrollColor = true,
    this.isDialog = false,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedLeading = isDialog
        ? FSymbolButton(
            icon: const Icon(Symbols.close_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
            label: context.l10n.btn_close,
          )
        : automaticallyImplyLeading
        ? _maybeBackButton(context, showHome: showHome)
        : null;

    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: resolvedLeading,
      centerTitle: !isDialog,
      notificationPredicate: enableScrollColor
          ? defaultScrollNotificationPredicate
          : (_) => false,
      actionsPadding: const .symmetric(horizontal: PADDING / 2),
      actions: actions,
      title: MouseRegion(
        cursor: _cursor,
        child: GestureDetector(
          onTap: () => scrollController?.springTo(context, 0),
          // Large titles shrink down to the normal size before they are cut off
          child: LayoutBuilder(
            builder: (context, constraints) => FittedBox(
              fit: .scaleDown,
              child: ConstrainedBox(
                constraints: .new(
                  maxWidth: constraints.maxWidth * UFont.getScale(context),
                ),
                child: FText(
                  title,
                  style: .titleLarge,
                  fontWeight: .w600,
                  fontRoundness: 100,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Widget? _maybeBackButton(BuildContext context, {bool showHome = false}) {
    if (kIsTest) {
      return FSymbolButton(
        onPressed: () {},
        label: MaterialLocalizations.of(context).backButtonTooltip,
        icon: const Icon(Symbols.arrow_back_rounded),
      );
    }

    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    if (!canPop) {
      return showHome
          ? FSymbolButton(
              onPressed: () => context.routes.home(replace: true),
              label: context.l10n.main_layout__home,
              icon: const Icon(Symbols.home_rounded),
            )
          : null;
    }

    return FSymbolButton(
      icon: const BackButtonIcon(),
      onPressed: () => Navigator.maybeOf(context)?.maybePop(),
      label: MaterialLocalizations.of(context).backButtonTooltip,
    );
  }
}
