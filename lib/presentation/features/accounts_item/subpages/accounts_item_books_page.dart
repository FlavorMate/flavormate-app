import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/order_by_constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/models/shared/enums/order_direction.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_id.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_id_books.dart';
import 'package:flavormate/presentation/common/mixins/f_order_mixin.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_lazy_sliver_grid.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_content_side_card.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_state.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AccountsItemBooksPage extends ConsumerStatefulWidget {
  final String id;

  const AccountsItemBooksPage({super.key, required this.id});

  String get providerKey => PageableState.accountBook.getId(id);

  PPageableStateProvider get pageProvider =>
      pPageableStateProvider(providerKey);

  @override
  ConsumerState<AccountsItemBooksPage> createState() =>
      _AccountsItemBooksPageState();
}

class _AccountsItemBooksPageState extends ConsumerState<AccountsItemBooksPage>
    with FOrderMixin<AccountsItemBooksPage> {
  final _scrollController = ScrollController();

  PRestAccountsIdBooksProvider get provider => pRestAccountsIdBooksProvider(
    accountId: widget.id,
    pageProviderId: widget.providerKey,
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
    final account = ref.watch(pRestAccountsIdProvider(widget.id)).value;

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.accounts_item_books_page__title,
        actions: [
          FSymbolButton(
            onPressed: handleFilterDialog,
            label: context.l10n.btn_filter,
            icon: const Icon(Symbols.filter_alt_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: FProviderState(
          provider: provider,
          onEmpty: FEmptyMessage(
            title: context.l10n.accounts_item_books_page__on_empty,
            icon: IconConstants.emptyIcon,
          ),
          onError: FEmptyMessage(
            title: context.l10n.accounts_item_books_page__on_error,
            icon: IconConstants.errorIcon,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              FConstrainedBoxSliver(
                maxWidth: FBreakpoint.mdValue,
                padding: const .all(PADDING),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    FPageIntroductionSliver(
                      shape: ShapeConstants.account,
                      icon: Symbols.book_rounded,
                      description: context.l10n
                          .accounts_item_books_page__description(
                            account?.displayName ?? '',
                          ),
                    ),

                    const FSizedBoxSliver(height: PADDING),

                    FLazySliverGrid(
                      key: orderKey,
                      provider: provider,
                      pageProvider: widget.pageProvider,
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
                            subtitle: item.visible
                                ? context.l10n.accounts_item_books_page__visible
                                : context
                                      .l10n
                                      .accounts_item_books_page__invisible,
                            imageSelector: item.cover?.url,
                            onTap: () => context.routes.libraryItem(item.id),
                            topLeft: topLeft,
                            topRight: topRight,
                            bottomLeft: bottomLeft,
                            bottomRight: bottomRight,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void handleFilterDialog() async {
    final result = await openFilterDialog();
    if (result != null) {
      ref.read(widget.pageProvider.notifier).reset();
    }
  }

  @override
  OrderDirection get defaultOrderDirection => OrderDirection.Descending;

  @override
  OrderBy get defaultOrderBy => OrderBy.CreatedOn;

  @override
  List<OrderBy> get allowedFilters => OrderByConstants.book;
}
