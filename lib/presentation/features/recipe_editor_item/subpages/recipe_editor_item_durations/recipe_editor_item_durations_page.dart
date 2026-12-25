import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_duration.dart';
import 'package:flavormate/core/utils/u_riverpod.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_group.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_icon.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_durations/providers/p_recipe_editor_item_durations.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_durations/widgets/recipe_editor_item_durations_page_duration_picker.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/widgets/recipe_editor_item_loading_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemDurationsPage extends ConsumerStatefulWidget {
  final String draftId;

  const RecipeEditorItemDurationsPage({super.key, required this.draftId});

  PRecipeEditorItemDurationsProvider get provider =>
      pRecipeEditorItemDurationsProvider(draftId);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemDurationsPageState();
}

class _RecipeEditorItemDurationsPageState
    extends ConsumerState<RecipeEditorItemDurationsPage> {
  bool _ready = false;

  final _scrollController = ScrollController();

  Duration _prepTime = Duration.zero;
  Duration _cookTime = Duration.zero;
  Duration _restTime = Duration.zero;

  @override
  void initState() {
    URiverpod.listenManual(ref, widget.provider, (data) {
      if (!_ready) {
        _prepTime = data.prepTime;
        _cookTime = data.cookTime;
        _restTime = data.restTime;
      }
      _ready = true;
    });
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.provider);

    if (!_ready) {
      return RecipeEditorItemLoadingPage(state: state);
    } else {
      return Scaffold(
        appBar: FAppBar(
          scrollController: _scrollController,
          title: context.l10n.recipe_editor_item_durations_page__title,
          actions: [
            FProgress(
              provider: widget.provider,
              color: context.colorScheme.onSurface,
              getProgress: (data) => data.durationProgress,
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
                      icon: Symbols.nest_clock_farsight_analog_rounded,
                      description: context
                          .l10n
                          .recipe_editor_item_durations_page__description,
                    ),

                    const FSizedBoxSliver(height: PADDING),

                    SliverToBoxAdapter(
                      child: Column(
                        spacing: PADDING,
                        children: [
                          FTileGroup(
                            items: [
                              FTile(
                                label: context
                                    .l10n
                                    .recipe_editor_item_durations_page__prep_time,
                                subLabel: _describe(_prepTime),
                                leading: const FTileIcon(
                                  icon: Symbols.countertops_rounded,
                                ),
                                onTap: setPrepTime,
                              ),
                              FTile(
                                label: context
                                    .l10n
                                    .recipe_editor_item_durations_page__cook_time,
                                subLabel: _describe(_cookTime),
                                leading: const FTileIcon(
                                  icon: Symbols.skillet_rounded,
                                ),
                                onTap: setCookTime,
                              ),
                              FTile(
                                label: context
                                    .l10n
                                    .recipe_editor_item_durations_page__rest_time,
                                subLabel: _describe(_restTime),
                                leading: const FTileIcon(
                                  icon: Symbols.snooze_rounded,
                                ),
                                onTap: setRestTime,
                              ),
                            ],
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
  }

  String _describe(Duration duration) {
    if (duration == Duration.zero) {
      return context.l10n.recipe_editor_item_durations_page__not_set;
    }
    return duration.beautify(context);
  }

  void setPrepTime() async {
    final response =
        await RecipeEditorItemDurationsPageDurationPicker.openDialog(
          context,
          duration: _prepTime,
        );

    if (response == null || !mounted) return;

    await ref.read(widget.provider.notifier).setPrepTime(response);

    if (!mounted) return;
    setState(() => _prepTime = response);
  }

  void setCookTime() async {
    final response =
        await RecipeEditorItemDurationsPageDurationPicker.openDialog(
          context,
          duration: _cookTime,
        );

    if (response == null || !mounted) return;

    await ref.read(widget.provider.notifier).setCookTime(response);

    if (!mounted) return;
    setState(() => _cookTime = response);
  }

  void setRestTime() async {
    final response =
        await RecipeEditorItemDurationsPageDurationPicker.openDialog(
          context,
          duration: _restTime,
        );

    if (response == null || !mounted) return;

    await ref.read(widget.provider.notifier).setRestTime(response);

    if (!mounted) return;
    setState(() => _restTime = response);
  }
}
