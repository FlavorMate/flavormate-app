import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:material_3_expressive/components/lists/components/m3e_card_list_item.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// The background of a row in a segmented M3E list.
///
/// Its corners react to touch, hover and focus. Unlike [M3EListItem], it doesn't cut off
/// long texts.
class FTileSurface extends StatelessWidget {
  final bool first;
  final bool last;

  /// The space below, for lists that don't separate the rows themselves.
  final double gap;

  final Color? color;

  /// The space after [child], if it isn't the default one.
  final double? endPadding;

  final VoidCallback? onTap;

  final Widget child;

  const FTileSurface({
    super.key,
    required this.first,
    required this.last,
    this.gap = 0,
    this.color,
    this.endPadding,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final listTheme = M3ETheme.of(context).listTheme;
    final itemTheme = listTheme.item;

    final onTap = this.onTap;

    final isDragged = FTileDragScope.of(context);
    final dragRadius = BorderRadius.circular(
      listTheme.reorder.resolvedDragRadius(listTheme),
    );

    final row = M3ECardListItem(
      index: 0,
      position: switch ((first, last)) {
        (true, true) => .single,
        (true, false) => .first,
        (false, true) => .last,
        (false, false) => .middle,
      },
      outerRadius: listTheme.cardList.outerRadius,
      innerRadius: listTheme.cardList.innerRadius,
      gap: 0,
      color: isDragged
          ? listTheme.reorder.resolvedDragColor(
              M3ETheme.of(context).colorScheme,
            )
          : color ?? context.colorScheme.surfaceContainer,
      resolvedBorderRadius: isDragged ? dragRadius : null,
      onTap: onTap == null ? null : (_) => onTap(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: itemTheme.minHeight),
        child: Padding(
          padding: .only(
            left: itemTheme.horizontalPadding,
            right: endPadding ?? itemTheme.horizontalPadding,
          ),
          child: child,
        ),
      ),
    );

    return Padding(
      padding: .only(bottom: last ? 0 : gap),
      child: Material(
        type: isDragged ? .canvas : .transparency,
        color: Colors.transparent,
        elevation: isDragged ? listTheme.reorder.dragElevation : 0,
        shadowColor: context.colorScheme.shadow,
        borderRadius: dragRadius,
        child: row,
      ),
    );
  }
}

/// Marks the row that is currently dragged.
///
/// `M3EListDragProxyScope` isn't used, because it darkens the row twice.
class FTileDragScope extends InheritedWidget {
  const FTileDragScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FTileDragScope>() != null;

  @override
  bool updateShouldNotify(FTileDragScope oldWidget) => false;
}
