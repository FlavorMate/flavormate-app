import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_surface.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A row of an `FSortableSliverList` with a handle to drag it.
class FSortableTile extends StatelessWidget {
  final int index;
  final int length;

  final String label;

  /// Shown below [label].
  final Widget? details;

  final Widget? leading;
  final Widget? trailing;

  final VoidCallback onTap;

  const FSortableTile({
    super.key,
    required this.index,
    required this.length,
    required this.label,
    this.details,
    this.leading,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final listTheme = M3ETheme.of(context).listTheme;

    return FTileSurface(
      first: index == 0,
      last: index == length - 1,
      gap: listTheme.cardList.gap,
      // The drag handle has its own padding
      endPadding: listTheme.item.horizontalPadding - _DragHandle.padding,
      onTap: onTap,
      child: FTile(
        label: label,
        details: details,
        leading: leading,
        trailing: Row(
          mainAxisSize: .min,
          children: [
            ?trailing,
            _DragHandle(index: index),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  static const double padding = 12;

  final int index;

  const _DragHandle({required this.index});

  @override
  Widget build(BuildContext context) {
    return ReorderableDragStartListener(
      index: index,
      child: const MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: Padding(
          padding: .all(padding),
          child: Icon(Symbols.reorder_rounded, size: 24),
        ),
      ),
    );
  }
}
