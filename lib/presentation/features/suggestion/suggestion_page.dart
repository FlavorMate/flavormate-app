import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/shared/enums/course.dart';
import 'package:flavormate/data/models/shared/enums/diet.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/data/repositories/features/recipes/p_rest_recipes_random.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sliver_grid.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_content_side_card.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_error.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_loading.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class SuggestionPage extends ConsumerStatefulWidget {
  final Course? course;

  const SuggestionPage({super.key, this.course});

  @override
  ConsumerState<SuggestionPage> createState() => _SuggestionPageState();
}

class _SuggestionPageState extends ConsumerState<SuggestionPage> {
  final ScrollController _scrollController = ScrollController();

  String get _title => switch (widget.course) {
    Course.MainDish => context.l10n.suggestion_page__title_cooking,
    Course.Bakery => context.l10n.suggestion_page__title_bakery,
    _ => context.l10n.suggestion_page__title,
  };

  String get _description => switch (widget.course) {
    .MainDish => context.l10n.suggestion_page__hint__main_dish,
    .Bakery => context.l10n.suggestion_page__hint__bakery,
    _ => '',
  };

  IconData get _icon => switch (widget.course) {
    .MainDish => Symbols.lunch_dining_rounded,
    .Bakery => Symbols.bakery_dining_rounded,
    _ => Symbols.fastfood_rounded,
  };

  PRestRecipesRandomProvider getProvider(
    Diet diet,
  ) => pRestRecipesRandomProvider(
    diet: diet,
    course: widget.course,
    pageProviderId: PageableState.unused.name,
  );

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(pRestAccountsSelfProvider);

    final onError = FEmptyMessage(
      title: context.l10n.suggestion_page__on_error,
      icon: IconConstants.errorIcon,
    );

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: _title,
      ),
      floatingActionButton: M3EFab(
        size: .regular,
        onPressed: () => reset(account.value?.diet),
        tooltip: context.l10n.suggestion_page__refresh,
        icon: const Icon(Symbols.refresh_rounded),
      ),
      body: SafeArea(
        child: switch (account) {
          AsyncValue(:final value?) => _buildSuggestions(
            context,
            getProvider(value.diet),
            onError,
          ),
          AsyncError() => FError(onError: onError),
          _ => const FLoading(),
        },
      ),
    );
  }

  Widget _buildSuggestions(
    BuildContext context,
    PRestRecipesRandomProvider provider,
    FEmptyMessage onError,
  ) {
    return FProviderState(
      provider: provider,
      onEmpty: FEmptyMessage(
        title: context.l10n.suggestion_page__on_empty,
        subtitle: context.l10n.suggestion_page__on_empty_hint,
        icon: IconConstants.emptyIcon,
      ),
      onError: onError,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          FConstrainedBoxSliver(
            maxWidth: FBreakpoint.mdValue,
            padding: const .all(PADDING),
            sliver: SliverMainAxisGroup(
              slivers: [
                FPageIntroductionSliver(
                  shape: ShapeConstants.search,
                  icon: _icon,
                  description: _description,
                ),

                const FSizedBoxSliver(height: PADDING),

                FSliverGrid(
                  provider: provider,
                  rowHeight: FContentSideCard.getHeight(context),
                  itemBuilder:
                      (
                        item, {
                        required index,
                        required topLeft,
                        required topRight,
                        required bottomLeft,
                        required bottomRight,
                      }) => FContentSideCard(
                        title: item.label,
                        imageSelector: item.cover?.url,
                        onTap: () => context.routes.recipesItem(item.id),
                        topLeft: topLeft,
                        topRight: topRight,
                        bottomLeft: bottomLeft,
                        bottomRight: bottomRight,
                      ),
                ),
              ],
            ),
          ),
          // Add some space so content doesn't overlap with FAB
          const FSizedBoxSliver(height: kFabHeight),
        ],
      ),
    );
  }

  void reset(Diet? diet) {
    if (diet == null) {
      ref.invalidate(pRestAccountsSelfProvider);
    } else {
      ref.invalidate(getProvider(diet));
    }
  }
}
