import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/shared/enums/course.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/data/repositories/features/recipes/p_rest_recipes_random.dart';
import 'package:flavormate/presentation/common/widgets/f_icon_card.dart';
import 'package:flavormate/presentation/common/widgets/f_scrollable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class HomeQuickActions extends ConsumerWidget {
  static const double _size = 125;

  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: FScrollable(
            child: Padding(
              padding: const EdgeInsets.all(PADDING / 2),
              child: IntrinsicHeight(
                child: Row(
                  spacing: PADDING / 2,
                  children: [
                    FIconCard(
                      width: _size,
                      icon: Symbols.lunch_dining_rounded,
                      label: context.l10n.home_quick_actions__cooking,
                      onTap: () =>
                          openSuggestion(context, course: Course.MainDish),
                    ),
                    FIconCard(
                      width: _size,
                      icon: Symbols.bakery_dining_rounded,
                      label: context.l10n.home_quick_actions__baking,
                      onTap: () =>
                          openSuggestion(context, course: Course.Bakery),
                    ),

                    FIconCard(
                      width: _size,
                      icon: Symbols.casino_rounded,
                      label: context.l10n.home_quick_actions__random,
                      onTap: () => openRecipe(context, ref),
                    ),
                    FIconCard(
                      width: _size,
                      icon: Symbols.chrome_reader_mode_rounded,
                      label: context.l10n.home_quick_actions__all_recipes,
                      onTap: () => context.routes.recipes(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> openSuggestion(BuildContext context, {Course? course}) async {
    return context.routes.suggestion(course);
  }

  Future<void> openRecipe(
    BuildContext context,
    WidgetRef ref, {
    Course? course,
  }) async {
    try {
      final diet = await ref.read(
        pRestAccountsSelfProvider.selectAsync((data) => data.diet),
      );

      final response = await ref.read(
        pRestRecipesRandomProvider(
          diet: diet,
          course: course,
          pageProviderId: PageableState.unused.name,
          pageSize: 1,
        ).future,
      );

      if (!context.mounted) return;
      if (response.data.isEmpty) {
        context.showTextSnackBar(
          context.l10n.home_quick_actions__no_recipe_available,
        );
        return;
      }

      await context.routes.recipesItem(response.data.first.id);
    } catch (_) {
      if (!context.mounted) return;

      // Otherwise, the next attempt gets the same error again
      if (ref.read(pRestAccountsSelfProvider).hasError) {
        ref.invalidate(pRestAccountsSelfProvider);
      }

      context.showErrorSnackBar(
        context.l10n.home_quick_actions__random_on_error,
      );
    }
  }
}
