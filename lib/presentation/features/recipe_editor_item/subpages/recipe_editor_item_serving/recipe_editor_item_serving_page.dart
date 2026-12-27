import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_number.dart';
import 'package:flavormate/core/utils/u_debouncer.dart';
import 'package:flavormate/core/utils/u_double.dart';
import 'package:flavormate/core/utils/u_riverpod.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_serving/providers/p_recipe_editor_item_serving.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/widgets/recipe_editor_item_loading_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemServingPage extends ConsumerStatefulWidget {
  const RecipeEditorItemServingPage({super.key, required this.draftId});

  final String draftId;

  PRecipeEditorItemServingProvider get provider =>
      pRecipeEditorItemServingProvider(draftId);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemServingPageState();
}

class _RecipeEditorItemServingPageState
    extends ConsumerState<RecipeEditorItemServingPage> {
  bool _ready = false;

  final _scrollController = ScrollController();

  final _amountController = TextEditingController();
  final _amountDebouncer = UDebouncer();
  final _labelController = TextEditingController();
  final _labelDebouncer = UDebouncer();

  @override
  void initState() {
    URiverpod.listenManual(ref, widget.provider, (data) {
      if (!_ready) {
        _amountController.text = UDouble.isPositive(data.amount)
            ? data.amount!.beautify
            : '';
        _labelController.text = data.label ?? '';
      }
      _ready = true;
    });

    super.initState();
  }

  @override
  void deactivate() {
    // Save what was typed just before leaving. In dispose, it's too late to use ref.
    _amountDebouncer.flush();
    _labelDebouncer.flush();
    super.deactivate();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _amountController.dispose();
    _amountDebouncer.dispose();
    _labelController.dispose();
    _labelDebouncer.dispose();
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
          title: context.l10n.recipe_editor_item_serving_page__title,
          actions: [
            FProgress(
              provider: widget.provider,
              color: context.colorScheme.onSurface,
              getProgress: (data) => data.validPercent,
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
                      icon: Symbols.restaurant_rounded,
                      description: context
                          .l10n
                          .recipe_editor_item_serving_page__description,
                    ),

                    const FSizedBoxSliver(height: PADDING),

                    SliverToBoxAdapter(
                      child: Column(
                        spacing: PADDING,
                        children: [
                          FTextFormField(
                            controller: _amountController,
                            label: context
                                .l10n
                                .recipe_editor_item_serving_page__amount,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: setAmount,
                            clear: () => setAmount(''),
                          ),
                          FTextFormField(
                            controller: _labelController,
                            label: context
                                .l10n
                                .recipe_editor_item_serving_page__label,
                            onChanged: setLabel,
                            clear: () => setLabel(''),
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

  void setAmount(String input) {
    _amountDebouncer.run(() {
      ref.read(widget.provider.notifier).setAmount(input);
    });
  }

  void setLabel(String input) {
    _labelDebouncer.run(() {
      ref.read(widget.provider.notifier).setLabel(input);
    });
  }
}
