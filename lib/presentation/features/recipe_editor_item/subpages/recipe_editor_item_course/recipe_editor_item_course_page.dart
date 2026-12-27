import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_optimistic_value.dart';
import 'package:flavormate/data/models/shared/enums/course.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_group.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_course/providers/p_recipe_editor_item_course.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemCoursePage extends ConsumerStatefulWidget {
  const RecipeEditorItemCoursePage({super.key, required this.draftId});

  final String draftId;

  PRecipeEditorItemCourseProvider get provider =>
      pRecipeEditorItemCourseProvider(draftId);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemCoursePageState();
}

class _RecipeEditorItemCoursePageState
    extends ConsumerState<RecipeEditorItemCoursePage> {
  final _scrollController = ScrollController();

  late final _course = UOptimisticValue<Course?>(() {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCourse = _course.resolve(ref.watch(widget.provider).value);

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.recipe_editor_item_course_page__title,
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
                    icon: Symbols.grocery_rounded,
                    description: context
                        .l10n
                        .recipe_editor_item_course_page__description,
                  ),

                  const FSizedBoxSliver(height: PADDING),

                  SliverToBoxAdapter(
                    child: FTileGroup(
                      items: [
                        for (final course in Course.values)
                          FTile.radio(
                            selected: selectedCourse == course,
                            label: course.getName(context),
                            onTap: () => set(course),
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
  void set(Course input) {
    final notifier = ref.read(widget.provider.notifier);
    _course.choose(input, () => notifier.set(input));
  }
}
