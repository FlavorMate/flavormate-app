import 'package:collection/collection.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/extensions/e_number.dart';
import 'package:flavormate/data/models/local/common_recipe/common_ingredient_group.dart';
import 'package:flavormate/presentation/common/widgets/f_icon_button.dart';
import 'package:flavormate/presentation/common/widgets/f_recipe/widgets/f_recipe_ingredient_list.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class FRecipeIngredientGroupList extends StatelessWidget {
  final bool compact;

  final List<CommonIngredientGroup> ingredientGroups;

  final void Function()? decreaseServing;
  final void Function()? increaseServing;

  final double amountFactor;
  final double newAmount;
  final String servingLabel;

  final bool checkable;

  const FRecipeIngredientGroupList({
    super.key,
    this.compact = false,
    required this.ingredientGroups,
    required this.decreaseServing,
    required this.increaseServing,
    required this.amountFactor,
    required this.newAmount,
    required this.servingLabel,
    this.checkable = false,
  });

  List<CommonIngredientGroup> get sortedIngredientGroups =>
      ingredientGroups.sorted((a, b) => a.index.compareTo(b.index));

  /// Without names, a single group is just a list.
  bool get _isGrouped =>
      ingredientGroups.length > 1 ||
      ingredientGroups.any((it) => EString.isNotEmpty(it.label));

  @override
  Widget build(BuildContext context) {
    if (!compact) {
      assert(decreaseServing != null);
      assert(increaseServing != null);
    }
    return Column(
      key: const ValueKey('ingredient-header'),
      spacing: PADDING,
      children: [
        if (!compact)
          FText(
            _isGrouped
                ? context.l10n.f_recipe_ingredient_group_list__title
                : context.l10n.f_recipe_ingredients,
            style: FTextStyle.headlineMedium,
            fontWeight: FontWeight.w500,
          ),

        if (!compact)
          Row(
            spacing: PADDING / 2,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FIconButton(
                onPressed: decreaseServing,
                tooltip: context.l10n.f_recipe_ingredient_group_list__less,
                icon: Symbols.remove_rounded,
              ),
              Text('${newAmount.beautify} $servingLabel'),
              FIconButton(
                onPressed: increaseServing,
                tooltip: context.l10n.f_recipe_ingredient_group_list__more,
                icon: Symbols.add_rounded,
              ),
            ],
          ),

        Column(
          spacing: PADDING * 2,
          children: [
            for (final ingredientGroup in sortedIngredientGroups)
              FRecipeIngredientList(
                ingredientGroup: ingredientGroup,
                factor: amountFactor,
                checkable: checkable,
              ),
          ],
        ),
      ],
    );
  }
}
