import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/order_by_constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/data/repositories/features/books/p_rest_books.dart';
import 'package:flavormate/presentation/common/mixins/f_order_mixin.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sliver_grid.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_content_full_card.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_group.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_icon.dart';
import 'package:flavormate/presentation/features/library/dialogs/create_book_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage>
    with FOrderMixin<LibraryPage> {
  final _scrollController = ScrollController();

  PRestBooksProvider get provider => pRestBooksProvider(
    pageProviderId: PageableState.unused.name,
    pageSize: -1,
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
    final self = ref.watch(pRestAccountsSelfProvider).value;
    final books = ref.watch(provider);

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.flavormate,
        automaticallyImplyLeading: false,
        actions: [
          FSymbolButton(
            onPressed: openFilterDialog,
            label: context.l10n.btn_filter,
            icon: const Icon(Symbols.filter_alt_rounded),
          ),
        ],
      ),
      floatingActionButton: M3EFab(
        size: .regular,
        onPressed: () => addBook(context, ref),
        tooltip: context.l10n.btn_add,
        icon: const Icon(Symbols.add_rounded),
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            FConstrainedBoxSliver(
              maxWidth: FBreakpoint.mdValue,
              padding: const .all(PADDING),
              sliver: SliverMainAxisGroup(
                slivers: [
                  FPageIntroductionSliver(
                    shape: ShapeConstants.firstLevel,
                    icon: Symbols.newsstand_rounded,
                    description: context.l10n.library_page__description,
                  ),

                  if (self != null) ...[
                    const FSizedBoxSliver(height: PADDING),

                    SliverToBoxAdapter(
                      child: FTileGroup(
                        title: context.l10n.library_page__quick_access,
                        items: [
                          FTile(
                            leading: const FTileIcon(
                              icon: Symbols.grocery_rounded,
                            ),
                            label: context.l10n.library_page__qa_recipes_title,
                            subLabel: context
                                .l10n
                                .library_page__qa_recipes_description,
                            onTap: () =>
                                context.routes.accountsItemRecipes(self.id),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const FSizedBoxSliver(height: PADDING),

                  SliverToBoxAdapter(
                    child: FText(
                      context.l10n.library_page__books,
                      style: .bodyMedium,
                      fontWeight: .w500,
                      color: .primary,
                    ),
                  ),

                  const FSizedBoxSliver(height: 4),

                  if (books.hasValue) ...[
                    if (books.value!.data.isEmpty)
                      SliverToBoxAdapter(
                        child: FText(
                          context.l10n.library_page__on_empty,
                          style: .bodyLarge,
                        ),
                      )
                    else
                      FSliverGrid(
                        provider: provider,
                        rowHeight: FContentFullCard.HEIGHT,
                        itemBuilder:
                            (
                              item, {
                              required index,
                              required topLeft,
                              required topRight,
                              required bottomLeft,
                              required bottomRight,
                            }) {
                              final stateLabel = item.visible
                                  ? context.l10n.library_page__book_public
                                  : context.l10n.library_page__book_private;

                              final recipeCountLabel = context.l10n
                                  .tags_page__recipe_counter(
                                    item.recipeCount,
                                  );

                              return FContentFullCard(
                                title: item.label,
                                subtitle: '$stateLabel   -   $recipeCountLabel',

                                blurRadius: 2,
                                imageSelector: item.cover?.url,
                                onTap: () =>
                                    context.routes.libraryItem(item.id),
                                topLeft: topLeft,
                                topRight: topRight,
                                bottomLeft: bottomLeft,
                                bottomRight: bottomRight,
                              );
                            },
                      ),
                  ],

                  const FSizedBoxSliver(height: PADDING),

                  const FSizedBoxSliver(height: kFabHeight),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> addBook(BuildContext context, WidgetRef ref) async {
    final response = await CreateBookDialog.openDialog(context);

    if (response?.isEmpty ?? true) return;

    final result = await ref.read(provider.notifier).createBook(response!);

    if (!context.mounted || !result.hasError) return;
    context.showErrorSnackBar(context.l10n.common__save_on_error);
  }

  @override
  OrderBy get defaultOrderBy => OrderBy.Label;

  @override
  List<OrderBy> get allowedFilters => OrderByConstants.book;
}
