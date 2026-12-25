import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flavormate/core/utils/u_font.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The bar at the top of a page. Changes its color while the page is scrolled.
class FAppBar extends StatelessWidget implements PreferredSizeWidget {
  static final height = M3EAppBarTheme.defaults.smallHeight;

  final String title;
  final List<Widget>? actions;
  final bool showHome;
  final bool automaticallyImplyLeading;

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
    this.isDialog = false,
    required this.scrollController,
  });

  /// The color of an [AppBar] at the top of the page and while it is scrolled.
  static Color getBackgroundColor(BuildContext context) {
    final M3EThemeData(:appBarTheme, :colorScheme) = M3ETheme.of(context);

    return WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.scrolledUnder)
          ? appBarTheme.scrolledBackgroundColor(colorScheme)
          : appBarTheme.backgroundColor(colorScheme),
    );
  }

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

    // The values of M3EAppBar. It lacks what this needs: space for a camera at the
    // side, titles in the middle of the page, buttons of any width, and readable
    // symbols in the status bar.
    return AppBar(
      toolbarHeight: height,
      backgroundColor: getBackgroundColor(context),
      automaticallyImplyLeading: false,
      leading: resolvedLeading,
      centerTitle: !isDialog,
      titleSpacing: resolvedLeading == null ? PADDING : 0,
      actionsPadding: const .only(right: PADDING / 4),
      actions: actions,
      title: _buildTitle(context),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final label = FText(
      title,
      style: .titleLarge,
      fontWeight: .w600,
      fontRoundness: 100,
      maxLines: 1,
      textOverflow: .ellipsis,
    );

    return MouseRegion(
      cursor: _cursor,
      child: GestureDetector(
        onTap: () => scrollController?.springTo(context, 0),
        // Large titles shrink down to the normal size before they are cut off
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth * UFont.getScale(context);

            return FittedBox(
              fit: .scaleDown,
              child: ConstrainedBox(
                constraints: .new(maxWidth: maxWidth),
                child: _fits(context, label, maxWidth)
                    ? label
                    : FText(
                        title,
                        style: .titleMedium,
                        fontWeight: .w600,
                        fontRoundness: 100,
                        textAlign: isDialog ? .start : .center,
                        maxLines: 2,
                        textOverflow: .ellipsis,
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  bool _fits(BuildContext context, FText text, double maxWidth) {
    final style = text.getStyle(context)!;
    return UFont.calcHeight(context, text.label, style, maxWidth: maxWidth) <=
        UFont.calcHeight(context, text.label, style);
  }

  @override
  Size get preferredSize => Size.fromHeight(height);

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
