import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/presentation/common/mixins/f_lazy_pages_mixin.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/components/loading_indicator/m3e_loading_indicator.dart';
import 'package:material_3_expressive/foundations/foundations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

class FLazySliverList<T> extends ConsumerStatefulWidget {
  final $AsyncNotifierProvider<dynamic, PageableDto<T>> provider;
  final PPageableStateProvider pageProvider;

  final ScrollController scrollController;

  final Widget Function(T data, int index, bool first, bool last) itemBuilder;

  /// Shown if the list was loaded, but has no items.
  final Widget? onEmpty;

  const FLazySliverList({
    required super.key,
    required this.provider,
    required this.pageProvider,
    required this.scrollController,
    required this.itemBuilder,
    this.onEmpty,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _FLazySliverList<T>();
}

class _FLazySliverList<T> extends ConsumerState<FLazySliverList<T>>
    with FLazyPagesMixin<T, FLazySliverList<T>> {
  @override
  ProviderListenable<AsyncValue<PageableDto<T>>> get lazyProvider =>
      widget.provider;

  @override
  PPageableStateProvider get lazyPageProvider => widget.pageProvider;

  @override
  ScrollController get lazyScrollController => widget.scrollController;

  @override
  Widget build(BuildContext context) {
    final theme = M3ETheme.of(context).listTheme.cardList;
    return SliverMainAxisGroup(
      slivers: [
        SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(height: theme.gap),
          itemBuilder: (context, index) => widget.itemBuilder.call(
            items[index],
            index,
            index == 0,
            index == items.length - 1,
          ),
        ),
        if (!loadingInProgress && items.isEmpty && widget.onEmpty != null)
          SliverToBoxAdapter(child: widget.onEmpty),
        if (loadingInProgress)
          const SliverPadding(
            padding: .all(PADDING),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: M3ELoadingIndicator(),
              ),
            ),
          ),
      ],
    );
  }
}
