import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_instruction_group_dto.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_color.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_sortable_list/f_sortable_sliver_list.dart';
import 'package:flavormate/presentation/common/widgets/f_sortable_list/f_sortable_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_page.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_instruction_groups/providers/p_recipe_editor_item_instruction_groups.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemInstructionGroupsPage extends ConsumerStatefulWidget {
  const RecipeEditorItemInstructionGroupsPage({
    super.key,
    required this.draftId,
  });

  final String draftId;

  PRecipeEditorItemInstructionGroupsProvider get provider =>
      pRecipeEditorItemInstructionGroupsProvider(draftId);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemInstructionGroupsPageState();
}

class _RecipeEditorItemInstructionGroupsPageState
    extends ConsumerState<RecipeEditorItemInstructionGroupsPage>
    with FProgressMixin {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FProviderPage(
      provider: widget.provider,
      appBarBuilder: (_, data) => FAppBar(
        scrollController: _scrollController,
        title: context.l10n.recipe_editor_item_instruction_groups_page__title,
        actions: [
          FProgressColor(
            state: calcProgress(data),
            color: context.colorScheme.onSurface,
          ),
        ],
      ),
      floatingActionButtonBuilder: (_, _) => M3EExtendedFab(
        icon: FProgressIcon(
          isRunning: isRunning('create'),
          icon: const Icon(Symbols.add_rounded),
        ),
        label: context
            .l10n
            .recipe_editor_item_instruction_groups_page__create_group,
        onPressed: createGroup,
      ),
      builder: (_, data) => data.isEmpty
          ? Center(
              child: FEmptyMessage(
                title: context
                    .l10n
                    .recipe_editor_item_instruction_groups_page__on_empty,
                icon: IconConstants.emptyIcon,
              ),
            )
          : CustomScrollView(
              controller: _scrollController,
              slivers: [
                FConstrainedBoxSliver(
                  maxWidth: FBreakpoint.smValue,
                  padding: const .all(PADDING),
                  sliver: FSortableSliverList(
                    items: data,
                    onReorder: reorder,
                    itemBuilder: (group, index) => FSortableTile(
                      key: ValueKey(group.id),
                      index: index,
                      length: data.length,
                      onTap: () => openGroup(group.id),
                      label: getName(context, group.label, index),
                      trailing: FProgressColor(
                        state: group.validPercent,
                        dynamicColors: true,
                      ),
                    ),
                  ),
                ),
                const FSizedBoxSliver(height: PADDING),
                const FSizedBoxSliver(height: kFabHeight),
              ],
            ),
      onError: FEmptyMessage(
        title:
            context.l10n.recipe_editor_item_instruction_groups_page__on_error,
        icon: IconConstants.errorIcon,
      ),
    );
  }

  /// If saving fails, `PSaveState` shows a message.
  void reorder(int oldIndex, int newIndex) {
    ref.read(widget.provider.notifier).reorder(oldIndex, newIndex);
  }

  void openGroup(String id) {
    context.routes.recipeEditorItemInstructionGroupsItem(widget.draftId, id);
  }

  void createGroup() async {
    final id = await runWithProgress(
      'create',
      () => ref.read(widget.provider.notifier).createGroup(),
    );

    if (!mounted || id == null) return;

    openGroup(id);
  }

  String getName(BuildContext context, String? val, int index) {
    return EString.isEmpty(val)
        ? context.l10n.recipe_editor_item_instruction_groups_page__label(
            index + 1,
          )
        : val!;
  }

  double calcProgress(List<RecipeDraftInstructionGroupDto> groups) {
    if (groups.isEmpty) return 0;
    return groups.where((group) => group.isValid).length / groups.length;
  }
}
