import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/presentation/common/mixins/f_lazy_pages_mixin.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/components/loading_indicator/m3e_loading_indicator.dart';
import 'package:material_3_expressive/foundations/foundations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

class FLazySliverGrid<T> extends ConsumerStatefulWidget {
  final $AsyncNotifierProvider<dynamic, PageableDto<T>> provider;
  final PPageableStateProvider pageProvider;

  final ScrollController scrollController;

  final double rowHeight;

  final Widget Function(
    T data, {
    required int index,
    required bool topLeft,
    required bool topRight,
    required bool bottomLeft,
    required bool bottomRight,
  })
  itemBuilder;

  const FLazySliverGrid({
    required super.key,
    required this.provider,
    required this.pageProvider,
    required this.scrollController,
    required this.rowHeight,
    required this.itemBuilder,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _FLazySliverGrid<T>();
}

class _FLazySliverGrid<T> extends ConsumerState<FLazySliverGrid<T>>
    with FLazyPagesMixin<T, FLazySliverGrid<T>> {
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
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final parentWidth = constraints.crossAxisExtent + 2 * PADDING;
        final crossAxisCount = switch (parentWidth) {
          >= FBreakpoint.mdValue => 2,
          >= FBreakpoint.smValue => 2,
          _ => 1,
        };

        return SliverMainAxisGroup(
          slivers: [
            SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: items.length == 1 ? 1 : crossAxisCount,
                mainAxisExtent: widget.rowHeight,
                mainAxisSpacing: theme.gap,
                crossAxisSpacing: theme.gap,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final effectiveCrossAxisCount = items.length == 1
                    ? 1
                    : crossAxisCount;

                final columnIndex = index % effectiveCrossAxisCount;
                final isFirstRow = index < effectiveCrossAxisCount;
                final hasItemBelow =
                    index + effectiveCrossAxisCount < items.length;
                final hasItemToRight =
                    columnIndex < effectiveCrossAxisCount - 1 &&
                    index + 1 < items.length;

                final topLeft = index == 0;
                final topRight = isFirstRow && !hasItemToRight;
                final bottomLeft = !hasItemBelow && columnIndex == 0;
                final bottomRight = !hasItemBelow && !hasItemToRight;

                return widget.itemBuilder.call(
                  items[index],
                  index: index,
                  topLeft: topLeft,
                  topRight: topRight,
                  bottomLeft: bottomLeft,
                  bottomRight: bottomRight,
                );
              },
            ),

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
      },
    );
  }
}
