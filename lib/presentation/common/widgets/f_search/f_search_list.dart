import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// The suggestions of an open search bar.
class FSearchList extends StatelessWidget {
  final int itemCount;
  final FTile Function(int index) itemBuilder;

  const FSearchList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const .all(PADDING),
      itemCount: itemCount,
      separatorBuilder: (_, _) =>
          SizedBox(height: M3ETheme.of(context).listTheme.cardList.gap),
      itemBuilder: (context, index) => FTile.manual(
        context: context,
        first: index == 0,
        last: index == itemCount - 1,
        // The view already has the usual color of the rows
        backgroundColor: context.colorScheme.surface,
        tile: itemBuilder(index),
      ),
    );
  }
}
