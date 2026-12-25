import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_surface.dart';
import 'package:material_ui/material_ui.dart';

/// A list whose rows can be sorted by dragging them. Its rows are `FSortableTile`s.
class FSortableSliverList<T> extends StatelessWidget {
  final List<T> items;

  /// Has to show the new order at once. `newIndex` is the position in the finished list.
  final void Function(int oldIndex, int newIndex) onReorder;

  /// Every row needs a key.
  final Widget Function(T item, int index) itemBuilder;

  const FSortableSliverList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return SliverReorderableList(
      itemCount: items.length,
      onReorderItem: onReorder,
      proxyDecorator: (child, _, _) => FTileDragScope(child: child),
      itemBuilder: (_, index) => itemBuilder(items[index], index),
    );
  }
}
