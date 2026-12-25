import 'dart:math';

import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/utils/u_double.dart';
import 'package:flavormate/data/models/local/common_recipe/common_nutrition.dart';
import 'package:flavormate/data/models/local/common_recipe/common_recipe.dart';
import 'package:flavormate/presentation/common/widgets/f_recipe/layouts/f_recipe_desktop_layout.dart';
import 'package:flavormate/presentation/common/widgets/f_recipe/layouts/f_recipe_mobile_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class FRecipe extends ConsumerStatefulWidget {
  final CommonRecipe recipe;
  final bool enableBookmark;
  final bool enableBring;
  final bool enableReview;
  final bool readOnly;
  final bool hasFab;

  final VoidCallback showAllFiles;

  final bool isAddingToBring;
  final VoidCallback? addToBring;
  final VoidCallback? addBookmark;
  final Future<bool> Function(double?)? setRating;

  final ScrollController controller;

  const FRecipe({
    super.key,
    required this.recipe,
    required this.enableBookmark,
    required this.enableBring,
    required this.enableReview,
    required this.readOnly,
    required this.showAllFiles,
    this.isAddingToBring = false,
    this.addToBring,
    this.addBookmark,
    this.setRating,
    this.hasFab = false,
    required this.controller,
  });

  @override
  ConsumerState<FRecipe> createState() => _FRecipeState();
}

class _FRecipeState extends ConsumerState<FRecipe> {
  double defaultAmount = -1;
  double newAmount = -1;

  double get amountFactor => newAmount / defaultAmount;

  @override
  void initState() {
    defaultAmount = widget.recipe.serving.amount;
    newAmount = widget.recipe.serving.amount;

    if (!kIsTest) {
      WakelockPlus.enable();
    }
    super.initState();
  }

  @override
  void dispose() {
    if (!kIsTest) {
      WakelockPlus.disable();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final useDesktop = FBreakpoint.gt(context, FBreakpoint.md);

        if (useDesktop) {
          return FRecipeDesktopLayout(
            recipe: widget.recipe,
            enableBookmark: widget.enableBookmark,
            enableBring: widget.enableBring,
            enableReview: widget.enableReview,
            readOnly: widget.readOnly,
            hasFab: widget.hasFab,
            showAllFiles: widget.showAllFiles,
            isAddingToBring: widget.isAddingToBring,
            addToBring: widget.addToBring,
            addBookmark: widget.addBookmark,
            setRating: widget.setRating,

            nutrition: calculateNutrition(widget.recipe),
            amountFactor: amountFactor,
            newAmount: newAmount,
            decreaseServing: decreaseFactor,
            increaseServing: increaseFactor,
            controller: widget.controller,
          );
        } else {
          return FRecipeMobileLayout(
            recipe: widget.recipe,
            enableBookmark: widget.enableBookmark,
            enableBring: widget.enableBring,
            enableReview: widget.enableReview,
            readOnly: widget.readOnly,
            hasFab: widget.hasFab,
            showAllFiles: widget.showAllFiles,
            isAddingToBring: widget.isAddingToBring,
            addToBring: widget.addToBring,
            addBookmark: widget.addBookmark,
            setRating: widget.setRating,

            nutrition: calculateNutrition(widget.recipe),
            amountFactor: amountFactor,
            newAmount: newAmount,
            decreaseServing: decreaseFactor,
            increaseServing: increaseFactor,
            controller: widget.controller,
          );
        }
      },
    );
  }

  CommonNutrition? calculateNutrition(CommonRecipe recipe) {
    final nutrition = <CommonNutrition>[];
    for (var iG in recipe.ingredientGroups) {
      for (var i in iG.ingredients) {
        if (i.nutrition == null || !UDouble.isPositive(i.amount)) continue;

        var nutritionalValue = CommonNutrition.empty();

        if (EString.isEmpty(i.nutrition!.openFoodFactsId)) {
          nutritionalValue = nutritionalValue.add(i.nutrition!);
        } else {
          final grams = i.unit?.unitRef.grams;

          // Without the weight, the values would be wrong
          if (grams == null) continue;

          // Open Food Facts values are for 100 g
          nutritionalValue = nutritionalValue.add(
            i.nutrition!.multiply(i.amount! * grams / 100),
          );
        }

        nutritionalValue = nutritionalValue.multiply(amountFactor);

        nutrition.add(nutritionalValue);
      }
    }

    final calculatedNutrition = nutrition.fold(
      CommonNutrition.empty(),
      (a, b) => a.add(b),
    );
    if (calculatedNutrition.exists) {
      return calculatedNutrition;
    } else {
      return null;
    }
  }

  void decreaseFactor() {
    if (newAmount > 1) setState(() => newAmount = max(1, newAmount - 1));
  }

  void increaseFactor() {
    setState(() => newAmount++);
  }
}
