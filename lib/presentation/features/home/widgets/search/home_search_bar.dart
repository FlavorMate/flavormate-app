import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_list.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/p_sp_search_history.dart';
import 'package:flavormate/data/models/features/search/search_dto.dart';
import 'package:flavormate/data/repositories/features/search/p_search.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_search/f_search_list.dart';
import 'package:flavormate/presentation/common/widgets/f_search/f_search_no_result.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_struct.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/features/home/widgets/search/providers/p_search_bar_value.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class HomeSearchBar extends ConsumerStatefulWidget {
  /// Whether the page is scrolled, so that the bar around it has another color.
  final bool isScrolledUnder;

  const HomeSearchBar({super.key, required this.isScrolledUnder});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomeSearchBarState();

  PSearchBarValueProvider get searchTermProvider => pSearchBarValueProvider;
}

class _HomeSearchBarState extends ConsumerState<HomeSearchBar> {
  final M3ESearchController _controller = M3ESearchController();

  PSearchProvider get provider =>
      pSearchProvider(_controller.text, filter: SearchDtoSource.values.toSet());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Screenshots have to look the same every time
    final searchHint = kIsTest
        ? context.l10n.home_search_bar__search_recipes
        : _randomSearchHint(context);

    final theme = M3ETheme.of(context);

    return M3ESearchAnchor(
      keyboardType: TextInputType.visiblePassword,
      searchController: _controller,
      // Only opens the search. Otherwise, screen readers find two text fields and read
      // the hint three times.
      builder: (_, controller) => Semantics(
        container: true,
        excludeSemantics: true,
        button: true,
        label: searchHint,
        onTap: controller.openView,
        child: CallbackShortcuts(
          bindings: {
            for (final key in const [
              LogicalKeyboardKey.enter,
              LogicalKeyboardKey.numpadEnter,
              LogicalKeyboardKey.space,
            ])
              SingleActivator(key): controller.openView,
          },
          child: M3ESearchBar(
            readOnly: true,
            expandOnFocus: false,
            // As wide as the content below, even on large screens
            constraints: .new(minHeight: theme.searchBarTheme.minHeight),
            backgroundColor: .all(
              theme.appBarTheme.searchFieldColor(
                theme.colorScheme,
                scrolledUnder: widget.isScrolledUnder,
              ),
            ),
            leading: const Icon(Symbols.search_rounded),
            hintText: searchHint,
            onTap: controller.openView,
          ),
        ),
      ),
      viewOnSubmitted: _search,
      viewHintText: context.l10n.home_search_bar__search_hint,
      viewLeading: FSymbolButton(
        onPressed: _close,
        label: MaterialLocalizations.of(context).backButtonTooltip,
        icon: const Icon(Symbols.arrow_back_rounded),
      ),
      // Its label can't be translated, and it doesn't clear the results
      showViewClearButton: false,
      viewTrailing: [
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _controller.text.isEmpty
              ? const SizedBox.shrink()
              : FSymbolButton(
                  onPressed: _reset,
                  label: context.l10n.btn_clear,
                  icon: const Icon(Symbols.close_rounded),
                ),
        ),
      ],
      viewBuilder: (_) => Consumer(
        builder: (_, ref, _) {
          final searchTerm = ref.watch(widget.searchTermProvider);
          final searchHistory = ref.watch(pSPSearchHistoryProvider);

          if (searchTerm.isBlank) {
            return _buildRecentSearches(context, ref, searchHistory);
          }

          return FProviderStruct(
            provider: provider,
            builder: (context, data) {
              if (data.data.isEmpty) {
                return const FSearchNoResult();
              } else {
                return FSearchList(
                  itemCount: data.data.length,
                  itemBuilder: (index) {
                    final suggestion = data.data[index];
                    return FTile(
                      leading: Icon(suggestion.source.icon, size: 24),
                      label: suggestion.label,
                      subLabel: suggestion.source.getName(context),
                      onTap: () => _openSuggestion(suggestion),
                    );
                  },
                );
              }
            },
            onError: FEmptyMessage(
              title: context.l10n.home_search_bar__search_on_error,
              icon: IconConstants.errorIcon,
            ),
          );
        },
      ),
      suggestionsBuilder: (_, _) => [],
      viewOnChanged: _onChange,
      viewOnClose: () async {
        await Future.delayed(Duration.zero);
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
  }

  Widget _buildRecentSearches(
    BuildContext context,
    WidgetRef ref,
    List<String> searchHistory,
  ) {
    return FSearchList(
      itemCount: searchHistory.length,
      itemBuilder: (index) {
        final historyItem = searchHistory[searchHistory.length - index - 1];

        return FTile(
          leading: const Icon(Symbols.history_rounded, size: 24),
          label: historyItem,
          trailing: FSymbolButton(
            onPressed: () {
              ref.read(pSPSearchHistoryProvider.notifier).remove(historyItem);
            },
            label: context.l10n.btn_delete,
            icon: Icon(
              Symbols.delete_rounded,
              color: context.colorScheme.error,
            ),
          ),
          onTap: () => _search(historyItem),
        );
      },
    );
  }

  void _search(String value) {
    _controller.clear();
    ref.read(pSPSearchHistoryProvider.notifier).add(value);
    ref.read(pSearchBarValueProvider.notifier).set(value);
    context.pop();
    context.routes.search();
  }

  void _openSuggestion(SearchDto suggestion) {
    ref.read(pSPSearchHistoryProvider.notifier).add(suggestion.label);
    _reset();
    context.pop();
    context.routes.searchResult(suggestion);
  }

  String _randomSearchHint(BuildContext context) => [
    context.l10n.home_search_bar__search_authors,
    context.l10n.home_search_bar__search_books,
    context.l10n.home_search_bar__search_categories,
    context.l10n.home_search_bar__search_recipes,
    context.l10n.home_search_bar__search_tags,
  ].random()!;

  void _onChange(String val) {
    ref.read(widget.searchTermProvider.notifier).set(val);
  }

  void _close() {
    _controller.closeView(null);
    _controller.clear();
    ref.read(pSearchBarValueProvider.notifier).set('');
  }

  void _reset() {
    _controller.clear();
    ref.read(pSearchBarValueProvider.notifier).set('');
  }
}
