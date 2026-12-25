import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_optimistic_value.dart';
import 'package:flavormate/data/models/shared/enums/diet.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_group.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_diet/providers/p_recipe_editor_item_diet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemDietPage extends ConsumerStatefulWidget {
  const RecipeEditorItemDietPage({super.key, required this.draftId});

  final String draftId;

  PRecipeEditorItemDietProvider get provider =>
      pRecipeEditorItemDietProvider(draftId);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemDietPageState();
}

class _RecipeEditorItemDietPageState
    extends ConsumerState<RecipeEditorItemDietPage> {
  final _scrollController = ScrollController();

  late final _diet = UOptimisticValue<Diet?>(() {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedDiet = _diet.resolve(ref.watch(widget.provider).value);

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.recipe_editor_item_diet_page__title,
        actions: [
          FProgress(
            provider: widget.provider,
            color: context.colorScheme.onSurface,
            getProgress: (data) => data != null ? 1 : 0,
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            FConstrainedBoxSliver(
              maxWidth: FBreakpoint.smValue,
              padding: const .all(PADDING),
              sliver: SliverMainAxisGroup(
                slivers: [
                  FPageIntroductionSliver(
                    shape: ShapeConstants.editor,
                    icon: Symbols.eco_rounded,
                    description:
                        context.l10n.recipe_editor_item_diet_page__description,
                  ),

                  const FSizedBoxSliver(height: PADDING),

                  SliverToBoxAdapter(
                    child: FTileGroup(
                      items: [
                        for (final diet in Diet.values)
                          FTile.radio(
                            selected: selectedDiet == diet,
                            label: diet.getName(context),
                            onTap: () => set(diet),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// If saving fails, `PSaveState` shows a message.
  void set(Diet input) {
    final notifier = ref.read(widget.provider.notifier);
    _diet.choose(input, () => notifier.set(input));
  }
}
