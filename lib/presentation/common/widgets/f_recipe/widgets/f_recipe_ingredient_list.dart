import 'package:collection/collection.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/data/models/local/common_recipe/common_ingredient.dart';
import 'package:flavormate/data/models/local/common_recipe/common_ingredient_group.dart';
import 'package:flavormate/presentation/common/widgets/f_table.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class FRecipeIngredientList extends StatelessWidget {
  final CommonIngredientGroup ingredientGroup;
  final double factor;
  final bool checkable;

  List<CommonIngredient> get sortedIngredients =>
      ingredientGroup.ingredients.sorted((a, b) => a.index.compareTo(b.index));

  const FRecipeIngredientList({
    super.key,
    required this.ingredientGroup,
    required this.factor,
    this.checkable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: PADDING,
      children: [
        if (ingredientGroup.label != null)
          FText(
            ingredientGroup.label!,
            style: FTextStyle.titleLarge,
            fontWeight: FontWeight.w500,
          ),

        FTable(
          header: [
            if (checkable) const SizedBox.shrink(),
            FText(
              context.l10n.f_recipe_ingredient_list__amount,
              style: .titleMedium,
              textAlign: .end,
            ),
            FText(
              context.l10n.f_recipe_ingredient_list__ingredient,
              style: .titleMedium,
              textAlign: .left,
            ),
          ],
          rows: [
            for (final ingredient in sortedIngredients)
              [
                if (checkable) _CheckedIndex(label: ingredient.label),
                FText(
                  ingredient.getAmountLabel(factor),
                  style: .bodyMedium,
                  textAlign: .end,
                ),
                FText(
                  ingredient.label,
                  style: .bodyMedium,
                  textAlign: .left,
                ),
              ],
          ],
          distributions: checkable
              ? const [
                  // With the padding of the cell
                  FixedColumnWidth(_CheckedIndex.size + 16),
                  FlexColumnWidth(0.35),
                  FlexColumnWidth(0.65),
                ]
              : const [FlexColumnWidth(0.3), FlexColumnWidth(0.7)],
        ),
      ],
    );
  }
}

class _CheckedIndex extends StatefulWidget {
  static const double size = 40;

  final String label;

  const _CheckedIndex({required this.label});

  @override
  State<StatefulWidget> createState() => _CheckedIndexState();
}

class _CheckedIndexState extends State<_CheckedIndex> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return M3ECheckbox(
      value: _selected,
      targetSize: _CheckedIndex.size,
      semanticLabel: widget.label,
      onChanged: toggle,
    );
  }

  void toggle(bool? val) {
    setState(() {
      _selected = val ?? false;
    });
  }
}
