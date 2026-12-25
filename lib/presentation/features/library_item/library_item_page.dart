import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/order_by_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/repositories/features/books/p_rest_books_id_recipes.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_order_mixin.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_lazy_sliver_grid.dart';
import 'package:flavormate/presentation/common/slivers/f_provider_state_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_content_side_card.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_menu_anchor.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_page.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/features/library_item/dialogs/edit_book_dialog.dart';
import 'package:flavormate/presentation/features/library_item/providers/p_library_item.dart';
import 'package:flavormate/presentation/features/library_item/widgets/library_item_info_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class LibraryItemPage extends ConsumerStatefulWidget {
  final String id;

  const LibraryItemPage({super.key, required this.id});

  PLibraryItemProvider get provider => pLibraryItemProvider(id);

  String get pageProviderId => PageableState.bookRecipes.getId(id);

  PPageableStateProvider get pageRecipeProvider =>
      pPageableStateProvider(pageProviderId);

  @override
  ConsumerState<LibraryItemPage> createState() => _LibraryItemPageState();
}

class _LibraryItemPageState extends ConsumerState<LibraryItemPage>
    with FOrderMixin<LibraryItemPage>, FProgressMixin {
  PRestBooksIdRecipesProvider get recipeProvider => pRestBooksIdRecipesProvider(
    bookId: widget.id,
    pageProviderId: widget.pageProviderId,
    orderBy: orderBy,
    orderDirection: orderDirection,
  );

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
      onError: FEmptyMessage(
        title: context.l10n.library_item_page__on_error,
        icon: IconConstants.errorIcon,
      ),
      appBarBuilder: (context, data) => FAppBar(
        title: data.book.label,
        scrollController: _scrollController,
        actions: [
          FSymbolButton(
            label: context.l10n.btn_filter,
            icon: const Icon(Symbols.filter_alt_rounded),
            onPressed: handleFilterDialog,
          ),

          if (data.isOwner || data.isAdmin)
            FMenuAnchor(
              isRunning: isRunning('menu'),
              children: [
                M3EMenuEntry(
                  leading: const Icon(Symbols.share_rounded),
                  label: data.book.visible
                      ? context.l10n.library_item_page__unshare
                      : context.l10n.library_item_page__share,
                  onPressed: () =>
                      toggleVisibility(context, ref, !data.book.visible),
                ),
                M3EMenuEntry(
                  leading: const Icon(Symbols.edit_rounded),
                  label: context.l10n.btn_edit,
                  onPressed: () => changeLabel(context, ref, data.book.label),
                ),
                M3EMenuEntry(
                  leading: const Icon(Symbols.delete_rounded),
                  label: context.l10n.btn_delete,
                  onPressed: () => deleteBook(context, ref),
                  isDestructive: true,
                ),
              ],
            ),
        ],
      ),
      floatingActionButtonBuilder: (context, data) => data.isOwner
          ? null
          : M3EExtendedFab(
              label: data.isSubscribed
                  ? context.l10n.library_item_page__unsubscribe
                  : context.l10n.library_item_page__subscribe,
              icon: FProgressIcon(
                isRunning: isRunning('subscribe'),
                icon: Icon(
                  data.isSubscribed
                      ? Symbols.heart_minus_rounded
                      : Symbols.heart_plus_rounded,
                ),
              ),
              onPressed: () => setSubscribed(context, ref, !data.isSubscribed),
            ),
      builder: (context, data) => CustomScrollView(
        controller: _scrollController,
        slivers: [
          FConstrainedBoxSliver(
            maxWidth: FBreakpoint.mdValue,
            padding: const .all(PADDING),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: LibraryItemInfoHeader(book: data.book),
                ),

                const FSizedBoxSliver(height: PADDING),

                FProviderStateSliver(
                  provider: recipeProvider,
                  onEmpty: FEmptyMessage(
                    title: context.l10n.library_item_page__recipes_on_empty,
                    // Only the owner can add recipes
                    subtitle: data.isOwner
                        ? context.l10n.library_item_page__recipes_on_empty_hint(
                            context.l10n.f_recipe_layout__save_recipe,
                          )
                        : null,
                    icon: IconConstants.emptyIcon,
                  ),
                  onError: FEmptyMessage(
                    title: context.l10n.library_item_page__recipes_on_error,
                    icon: IconConstants.errorIcon,
                  ),
                  child: FLazySliverGrid(
                    key: orderKey,
                    provider: recipeProvider,
                    pageProvider: widget.pageRecipeProvider,
                    scrollController: _scrollController,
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
                ),

                // Padding to prevent fab hiding items
                if (!data.isOwner)
                  const FSizedBoxSliver(height: kFabHeight + PADDING),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> setSubscribed(
    BuildContext context,
    WidgetRef ref,
    bool subscribed,
  ) async {
    final response = await runWithProgress(
      'subscribe',
      () => ref.read(widget.provider.notifier).setSubscribed(subscribed),
    );

    if (!context.mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(context.l10n.common__save_on_error);
    }
  }

  Future<void> toggleVisibility(
    BuildContext context,
    WidgetRef ref,
    bool visible,
  ) async {
    final response = await runWithProgress(
      'menu',
      () => ref.read(widget.provider.notifier).setVisibility(visible),
    );

    if (!context.mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(context.l10n.common__save_on_error);
    }
  }

  Future<void> changeLabel(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final renamed = await EditBookDialog.openDialog(
      context,
      label: current,
      onSubmit: (label) => ref.read(widget.provider.notifier).setLabel(label),
    );

    if (!context.mounted || renamed != true) return;
    context.showTextSnackBar(context.l10n.library_item_page__edit_book_success);
  }

  Future<void> deleteBook(BuildContext context, WidgetRef ref) async {
    final response = await openConfirmDialog(
      context,
      title: context.l10n.library_item_page__delete_book,
    );

    if (!context.mounted || response != true) return;

    final result = await runWithProgress(
      'menu',
      () => ref.read(widget.provider.notifier).deleteBook(),
    );

    if (!context.mounted || result == null) return;

    if (!result.hasError) {
      context.showTextSnackBar(
        context.l10n.library_item_page__delete_book_success,
      );
      context.pop();
    } else {
      context.showErrorSnackBar(
        context.l10n.library_item_page__delete_book_failure,
      );
    }
  }

  void handleFilterDialog() async {
    final result = await openFilterDialog();
    if (result != null) {
      ref.read(widget.pageRecipeProvider.notifier).reset();
    }
  }

  @override
  OrderBy get defaultOrderBy => OrderBy.Label;

  @override
  List<OrderBy> get allowedFilters => OrderByConstants.recipe;
}
