import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/presentation/common/dialogs/f_full_screen_dialog.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_lazy_sliver_list.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_state.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// A list that loads more items while scrolling. Covers the whole screen on phones
/// and is a normal dialog if there is more space.
///
/// Open it with [openFullScreenDialog] and `isAdaptive`.
class FListDialog<T> extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  /// Changes the list, for example its order.
  final Widget? action;

  final $AsyncNotifierProvider<dynamic, PageableDto<T>> provider;
  final PPageableStateProvider pageProvider;
  final FEmptyMessage onEmpty;
  final FEmptyMessage onError;

  final Key listKey;
  final ScrollController scrollController;
  final Widget Function(T data, int index, bool first, bool last) itemBuilder;

  const FListDialog({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
    this.action,
    required this.provider,
    required this.pageProvider,
    required this.onEmpty,
    required this.onError,
    required this.listKey,
    required this.scrollController,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return FFullScreenDialog.isNeeded(context)
        ? _buildFullScreen()
        : _buildDialog(context);
  }

  Widget _buildFullScreen() {
    return FFullScreenDialog(
      title: title,
      scrollController: scrollController,
      actions: [?action],
      body: _buildState(
        CustomScrollView(
          controller: scrollController,
          slivers: [
            FConstrainedBoxSliver(
              maxWidth: FBreakpoint.smValue,
              padding: const .all(PADDING),
              sliver: SliverMainAxisGroup(
                slivers: [
                  FPageIntroductionSliver(
                    shape: ShapeConstants.secondLevel,
                    icon: icon,
                    description: description,
                  ),
                  const FSizedBoxSliver(height: PADDING),
                  _buildList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialog(BuildContext context) {
    // Shows messages in front of the page
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: .expand,
        children: [
          // For screen readers, there is a button
          GestureDetector(
            behavior: .opaque,
            excludeFromSemantics: true,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          M3EDialogInset(
            padding: M3ETheme.of(context).dialogTheme.screenMargin,
            child: Material(
              type: .transparency,
              child: M3EDialog(
                icon: Icon(icon),
                title: title,
                topDivider: true,
                bottomDivider: true,
                scrollController: scrollController,
                content: Column(
                  spacing: PADDING,
                  children: [
                    FText(description, style: .bodyMedium, textAlign: .center),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 150),
                      child: _buildState(
                        CustomScrollView(
                          primary: false,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          slivers: [_buildList()],
                        ),
                      ),
                    ),
                  ],
                ),
                leadingAction: action,
                actions: [
                  M3EButton.text(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(context.l10n.btn_close),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildState(Widget child) {
    return FProviderState(
      provider: provider,
      onError: onError,
      onEmpty: onEmpty,
      child: child,
    );
  }

  Widget _buildList() {
    return FLazySliverList(
      key: listKey,
      provider: provider,
      pageProvider: pageProvider,
      scrollController: scrollController,
      itemBuilder: itemBuilder,
    );
  }
}
