import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/order_by_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/local/common_recipe/common_recipe.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/repositories/features/books/p_rest_books_own.dart';
import 'package:flavormate/presentation/common/dialogs/f_full_screen_dialog.dart';
import 'package:flavormate/presentation/common/dialogs/f_list_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_order_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipesItemSaveInBookDialog extends ConsumerStatefulWidget {
  final CommonRecipe recipe;

  const RecipesItemSaveInBookDialog({super.key, required this.recipe});

  static Future<void> openDialog(
    BuildContext context, {
    required CommonRecipe recipe,
  }) async {
    await openFullScreenDialog(
      context,
      isAdaptive: true,
      builder: (_) => RecipesItemSaveInBookDialog(recipe: recipe),
    );
  }

  String get pageProviderId => PageableState.recipeAddBook.name;

  PPageableStateProvider get pageProvider =>
      pPageableStateProvider(pageProviderId);

  @override
  ConsumerState<RecipesItemSaveInBookDialog> createState() =>
      _RecipesItemSaveInBookDialogState();
}

class _RecipesItemSaveInBookDialogState
    extends ConsumerState<RecipesItemSaveInBookDialog>
    with FOrderMixin<RecipesItemSaveInBookDialog> {
  final _scrollController = ScrollController();

  PRestBooksOwnProvider get provider => pRestBooksOwnProvider(
    pageProviderId: widget.pageProviderId,
    orderBy: orderBy,
    orderDirection: orderDirection,
  );

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FListDialog(
      title: context.l10n.recipes_item_save_in_book_dialog__title,
      icon: Symbols.bookmark_add_rounded,
      description: context.l10n.recipes_item_save_in_book_dialog__description,
      provider: provider,
      pageProvider: widget.pageProvider,
      onError: FEmptyMessage(
        title: context.l10n.recipes_item_save_in_book_dialog__on_error,
        icon: IconConstants.errorIcon,
      ),
      onEmpty: FEmptyMessage(
        title: context.l10n.recipes_item_save_in_book_dialog__on_empty,
        icon: IconConstants.emptyIcon,
      ),
      listKey: orderKey,
      scrollController: _scrollController,
      itemBuilder: (item, index, first, last) {
        return FutureBuilder(
          future: recipeInBook(item.id, widget.recipe.id),
          builder: (context, data) {
            return FTile.manual(
              first: first,
              last: last,
              context: context,
              disabled: !data.hasData,
              tile: FTile.checkbox(
                disabled: !data.hasData,
                selected: data.data == true,
                label: item.label,
                subLabel: context.l10n.categories_page__recipe_counter(
                  item.recipeCount,
                ),
                onTap: () => setRecipeInBook(
                  item.id,
                  widget.recipe.id,
                  inBook: data.data != true,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> recipeInBook(String bookId, String recipeId) async {
    return await ref.read(provider.notifier).isRecipeInBook(bookId, recipeId);
  }

  Future<void> setRecipeInBook(
    String bookId,
    String recipeId, {
    required bool inBook,
  }) async {
    final response = await ref
        .read(provider.notifier)
        .setRecipeInBook(bookId, recipeId, inBook: inBook);

    if (!mounted) return;

    if (response.hasError) {
      context.showErrorSnackBar(context.l10n.common__save_on_error);
    }

    resetLazyList(() => ref.read(widget.pageProvider.notifier).reset());
  }

  void handleFilterDialog() async {
    final result = await openFilterDialog();
    if (result != null) {
      ref.read(widget.pageProvider.notifier).reset();
    }
  }

  @override
  List<OrderBy> get allowedFilters => OrderByConstants.book;

  @override
  OrderBy get defaultOrderBy => OrderBy.Label;
}
