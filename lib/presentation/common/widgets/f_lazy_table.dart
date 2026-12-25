import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/presentation/common/mixins/f_lazy_pages_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_2d_table.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

class FLazyTable<T> extends ConsumerStatefulWidget {
  final $AsyncNotifierProvider<dynamic, PageableDto<T>> provider;
  final PPageableStateProvider pageProvider;

  final ScrollController scrollController;

  final List<FExpressiveTableColumn<T>> columns;

  final void Function(int index, T item)? onRowTap;

  final double rowHeight;
  final double headerHeight;
  final bool pinnedHeader;
  final bool pinnedColumn;

  final EdgeInsets tablePadding;
  final EdgeInsets cellPadding;

  const FLazyTable({
    required super.key,
    required this.provider,
    required this.pageProvider,
    required this.scrollController,
    required this.columns,
    required this.onRowTap,
    this.rowHeight = 56,
    this.headerHeight = 56,
    this.pinnedHeader = true,
    this.pinnedColumn = false,
    this.tablePadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.cellPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _FLazyList<T>();
}

class _FLazyList<T> extends ConsumerState<FLazyTable<T>>
    with FLazyPagesMixin<T, FLazyTable<T>> {
  @override
  ProviderListenable<AsyncValue<PageableDto<T>>> get lazyProvider =>
      widget.provider;

  @override
  PPageableStateProvider get lazyPageProvider => widget.pageProvider;

  @override
  ScrollController get lazyScrollController => widget.scrollController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: FExpressiveTableView<T>(
            scrollController: widget.scrollController,
            data: items,
            columns: widget.columns,
            onRowTap: widget.onRowTap,
            rowHeight: widget.rowHeight,
            headerHeight: widget.headerHeight,
            pinnedHeader: widget.pinnedHeader,
            pinnedColumn: widget.pinnedColumn,
            tablePadding: widget.tablePadding,
            cellPadding: widget.cellPadding,
          ),
        ),
        if (loadingInProgress)
          const Padding(
            padding: EdgeInsets.all(PADDING),
            child: Center(child: M3ELoadingIndicator()),
          ),
        const SizedBox(height: PADDING),
        const SizedBox(height: kFabHeight),
        const SizedBox(height: PADDING),
      ],
    );
  }
}
