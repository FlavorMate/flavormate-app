import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the pages of a list one after another while the user scrolls.
///
/// If the provider reloads, all pages loaded so far are requested again. The old
/// items stay visible until then, so the list keeps its scroll position.
mixin FLazyPagesMixin<T, W extends ConsumerStatefulWidget> on ConsumerState<W> {
  static const double _loadMoreThresholdPx = 50;

  ProviderListenable<AsyncValue<PageableDto<T>>> get lazyProvider;
  PPageableStateProvider get lazyPageProvider;
  ScrollController get lazyScrollController;

  /// The items of all loaded pages.
  final List<T> items = [];

  int _loadedPages = 0;
  int _totalPages = 0;

  /// Whether the first or the next page is loading.
  bool loadingInProgress = true;

  /// Collects the pages while the list is reloading.
  List<T>? _reloadedItems;
  int _reloadedPages = 0;

  @override
  void initState() {
    super.initState();

    ref.listenManual(lazyProvider, fireImmediately: true, (_, asyncData) {
      // After an error, value still contains the previous page
      if (asyncData.isLoading || asyncData.hasError) return;

      final value = asyncData.value;
      if (value != null) _onPage(value);
    });

    lazyScrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    lazyScrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onPage(PageableDto<T> value) {
    // The server counts from 1
    final page = value.metadata.currentPage;
    final isFirstPage = page <= 1;

    _totalPages = value.metadata.totalPages;

    if (_reloadedItems == null) {
      if (isFirstPage && _loadedPages <= 1) {
        return _show(value.data, 1);
      }
      if (_loadedPages > 0 && page == _loadedPages + 1) {
        return _show([...items, ...value.data], page);
      }
    }

    if (isFirstPage) {
      _reloadedItems = [...value.data];
      _reloadedPages = 1;
    } else if (_reloadedItems != null && page == _reloadedPages + 1) {
      _reloadedItems!.addAll(value.data);
      _reloadedPages = page;
    } else {
      // A page in between has changed, so start again from the first one
      _reloadedItems = [];
      _reloadedPages = 0;
      _changePage((notifier) => notifier.reset());
      return;
    }

    if (_reloadedPages >= _loadedPages || page >= _totalPages) {
      _show(_reloadedItems!, _reloadedPages);
    } else {
      _changePage((notifier) => notifier.increment());
    }
  }

  void _show(List<T> newItems, int pages) {
    setState(() {
      // Copy first, because newItems may contain the current items
      final copy = [...newItems];
      items
        ..clear()
        ..addAll(copy);

      _loadedPages = pages;
      _reloadedItems = null;
      _reloadedPages = 0;
      loadingInProgress = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !lazyScrollController.hasClients) return;

      final hasScrollableContent =
          lazyScrollController.position.maxScrollExtent > 0;
      if (!hasScrollableContent) _loadMoreItems();
    });
  }

  void _onScroll() {
    final position = lazyScrollController.position;

    final atEnd =
        position.pixels >= position.maxScrollExtent - _loadMoreThresholdPx;
    if (atEnd && position.maxScrollExtent > 0) _loadMoreItems();
  }

  void _loadMoreItems() {
    final canLoadMore =
        !loadingInProgress &&
        _reloadedItems == null &&
        _loadedPages < _totalPages;

    if (!canLoadMore) return;

    setState(() => loadingInProgress = true);

    _changePage((notifier) => notifier.increment());
  }

  /// Providers can't be changed while widgets are being built, so wait until then.
  void _changePage(void Function(PPageableState notifier) change) {
    Future.microtask(() {
      if (mounted) change(ref.read(lazyPageProvider.notifier));
    });
  }
}
