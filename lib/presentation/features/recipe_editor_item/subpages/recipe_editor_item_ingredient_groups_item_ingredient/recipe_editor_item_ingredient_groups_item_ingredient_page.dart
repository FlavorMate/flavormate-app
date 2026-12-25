import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_number.dart';
import 'package:flavormate/core/utils/u_debouncer.dart';
import 'package:flavormate/core/utils/u_double.dart';
import 'package:flavormate/core/utils/u_riverpod.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_ingredient_group_dto.dart';
import 'package:flavormate/data/models/features/unit/unit_dto.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/dialogs/f_full_screen_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_responsive.dart';
import 'package:flavormate/presentation/common/widgets/f_status_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_ingredient_groups_item_ingredient/dialogs/recipe_editor_item_ingredient_groups_item_ingredient_page_nutrition_picker.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_ingredient_groups_item_ingredient/providers/p_recipe_editor_item_ingredient_groups_item_ingredient.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_ingredient_groups_item_ingredient/widgets/recipe_editor_item_ingredient_groups_item_ingredient_page_unit_picker.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/widgets/recipe_editor_item_loading_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemIngredientGroupsItemIngredientPage
    extends ConsumerStatefulWidget {
  const RecipeEditorItemIngredientGroupsItemIngredientPage({
    super.key,
    required this.draftId,
    required this.ingredientGroupId,
    required this.ingredientId,
  });

  final String draftId;
  final String ingredientGroupId;
  final String ingredientId;

  PRecipeEditorItemIngredientGroupsItemIngredientProvider get provider =>
      pRecipeEditorItemIngredientGroupsItemIngredientProvider(
        draftId,
        ingredientGroupId,
        ingredientId,
      );

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorIngredientPageState();
}

class _RecipeEditorIngredientPageState
    extends ConsumerState<RecipeEditorItemIngredientGroupsItemIngredientPage>
    with FProgressMixin {
  final _scrollController = ScrollController();

  bool _ready = false;

  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _amountDebouncer = UDebouncer();
  final _labelController = TextEditingController();
  final _labelDebouncer = UDebouncer();

  UnitLocalizedDto? _unit;
  RecipeDraftIngredientGroupItemNutritionDto? _nutrition;

  @override
  void initState() {
    URiverpod.listenManual(ref, widget.provider, (data) {
      if (!_ready) {
        _amountController.text = data.amount?.beautify ?? '';
        _labelController.text = data.label ?? '';
        _ready = true;
      }

      _nutrition = data.nutrition;
      _unit = data.unit;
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
          title: context
              .l10n
              .recipe_editor_item_ingredient_groups_item_ingredient_page__title,
          actions: [
            FProgress(
              provider: widget.provider,
              color: context.colorScheme.onSurface,
              getProgress: (instruction) => instruction.validPercent,
            ),
            FSymbolButton(
              onPressed: deleteInstruction,
              label: context.l10n.btn_delete,
              icon: FProgressIcon(
                isRunning: isRunning('delete'),
                icon: Icon(
                  Symbols.delete_rounded,

                  color: context.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: FResponsive(
            controller: _scrollController,
            child: Form(
              key: _formKey,
              child: Column(
                spacing: PADDING,
                children: [
                  FTextFormField(
                    controller: _amountController,
                    label: context
                        .l10n
                        .recipe_editor_item_ingredient_groups_item_ingredient_page__amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: setAmount,
                    clear: () => setAmount(''),
                  ),
                  RecipeEditorItemIngredientGroupsItemIngredientPageUnitPicker(
                    initialValue: _unit?.labelSg,
                    onSelected: setUnit,
                    clear: () => setUnit(null),
                  ),

                  FTextFormField(
                    controller: _labelController,
                    label: context
                        .l10n
                        .recipe_editor_item_ingredient_groups_item_ingredient_page__label,
                    onChanged: setLabel,
                    clear: () => setLabel(''),
                  ),

                  M3EButton.icon(
                    onPressed: openNutrition,
                    icon: FStatusIcon(active: _nutrition?.exists ?? false),
                    label: Text(
                      context
                          .l10n
                          .recipe_editor_item_ingredient_groups_item_ingredient_page__nutrition,
                    ),
                  ),

                  /// Needed to prevent UI behind FAB
                  const SizedBox(height: 56),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }

  void setLabel(String label) {
    _labelDebouncer.run(() {
      ref.read(widget.provider.notifier).setLabel(label);
    });
  }

  void setAmount(String input) {
    _amountDebouncer.run(() {
      ref.read(widget.provider.notifier).setAmount(input);
    });
  }

  void setUnit(UnitLocalizedDto? unit) {
    ref.read(widget.provider.notifier).setUnit(unit?.id);
  }

  void openNutrition() async {
    final response =
        await openFullScreenDialog<RecipeDraftIngredientGroupItemNutritionDto>(
          context,
          builder: (_) =>
              RecipeEditorItemIngredientGroupsItemIngredientPageNutritionPicker(
                amount: UDouble.tryParsePositive(_amountController.text),
                unit: _unit,
                nutrition:
                    _nutrition ??
                    RecipeDraftIngredientGroupItemNutritionDto.create(),
              ),
        );

    if (response == null) return;

    setState(() {
      _nutrition = response;
    });
    ref.read(widget.provider.notifier).setNutrition(response);
  }

  void deleteInstruction() async {
    final response = await openConfirmDialog(
      context,
      title: context
          .l10n
          .recipe_editor_item_ingredient_groups_item_ingredient_page__delete,
    );

    if (response != true || !mounted) return;
    // Saving a pending change would create the deleted item again
    _amountDebouncer.cancel();
    _labelDebouncer.cancel();

    final deleted = await runWithProgress(
      'delete',
      () => ref.read(widget.provider.notifier).delete(),
    );

    if (!mounted || deleted == null) return;
    if (deleted) context.pop();
  }
}
