import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/order_by_constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_date_time.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/core/storage/secure_storage/providers/p_ss_jwt.dart';
import 'package:flavormate/data/models/core/auth/session_dto.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/repositories/core/auth/p_sessions.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_order_mixin.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_lazy_sliver_list.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_state.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile.dart';
import 'package:flavormate/presentation/features/settings/settings_account/settings_account_sessions/dialogs/settings_account_sessions_info_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/v4.dart';

class SettingsAccountSessionsPage extends ConsumerStatefulWidget {
  const SettingsAccountSessionsPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SettingsAccountSessionsPageState();

  PPageableStateProvider get pageProvider =>
      pPageableStateProvider(pageProviderId);

  String get pageProviderId => PageableState.sessions.name;
}

class _SettingsAccountSessionsPageState
    extends ConsumerState<SettingsAccountSessionsPage>
    with FOrderMixin, FProgressMixin {
  late String seed;

  PSessionsProvider get provider => pSessionsProvider(
    pageId: widget.pageProviderId,
    orderBy: orderBy,
    orderDirection: orderDirection,
  );

  final _scrollController = ScrollController();

  @override
  void initState() {
    seed = const UuidV4().generate();
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSessionId = ref.watch(
      // Without a login while logging out
      pSSJwtProvider.select((it) => it.value?.sessionId),
    );

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.settings_account_sessions_page__title,
        actions: [
          FSymbolButton(
            onPressed: handleFilterDialog,
            label: context.l10n.btn_filter,
            icon: const Icon(Symbols.filter_alt_rounded),
          ),
        ],
      ),
      floatingActionButton: M3EFab(
        size: .regular,
        onPressed: () => deleteAllSessionsButCurrent(),
        tooltip: context.l10n.settings_account_sessions_page__delete_all,
        icon: FProgressIcon(
          isRunning: isRunning('all'),
          icon: const Icon(Symbols.logout_rounded),
        ),
      ),
      body: SafeArea(
        child: FProviderState(
          provider: provider,
          onEmpty: const FEmptyMessage(
            // This state should never happen
            title: '',
            icon: IconConstants.emptyIcon,
          ),
          onError: FEmptyMessage(
            title: context.l10n.settings_account_sessions_page__on_error,
            icon: IconConstants.errorIcon,
          ),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              FConstrainedBoxSliver(
                maxWidth: FBreakpoint.smValue,
                padding: const .all(PADDING),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    FPageIntroductionSliver(
                      shape: ShapeConstants.settings,
                      icon: Symbols.key_rounded,
                      description:
                          context.l10n.settings_account_sessions_page__hint,
                    ),

                    const FSizedBoxSliver(height: PADDING),

                    FLazySliverList(
                      key: ValueKey('${orderKey.value}-$seed'),
                      provider: provider,
                      pageProvider: widget.pageProvider,
                      scrollController: _scrollController,

                      itemBuilder: (item, index, first, last) {
                        final link = item;

                        final currentSession = link.id == currentSessionId;

                        return FTile.manual(
                          first: first,
                          last: last,
                          context: context,
                          tile: FTile(
                            label: link.userAgent?.device ?? '-',
                            subLabel: [
                              if (currentSession)
                                context
                                    .l10n
                                    .settings_account_sessions_page__current,
                              link.createdAt.formatter.dateTime.yyMMddHHmm(
                                context,
                              ),
                            ].join(' · '),
                            onTap: () => openInfoDialog(context, link),
                            trailing: currentSession
                                ? null
                                : FSymbolButton(
                                    onPressed: () => deleteSession(link),
                                    label: context.l10n.btn_delete,
                                    icon: FProgressIcon(
                                      isRunning: isRunning(link.id),
                                      icon: Icon(
                                        Symbols.delete_rounded,
                                        color: context.colorScheme.error,
                                      ),
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),

                    const FSizedBoxSliver(height: PADDING),

                    const FSizedBoxSliver(height: kFabHeight),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void openInfoDialog(BuildContext context, SessionDto session) async {
    await SettingsAccountSessionsInfoDialog.openDialog(
      context,
      session: session,
    );
  }

  Future<void> deleteSession(SessionDto session) async {
    final result = await openConfirmDialog(
      context,
      title: context.l10n.settings_account_sessions_page__delete_title,
      content: context.l10n.settings_account_sessions_page__delete_hint,
    );

    if (!mounted || result != true) return;

    final response = await runWithProgress(
      session.id,
      () => ref.read(provider.notifier).delete(id: session.id),
    );

    if (!mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(
        context.l10n.settings_account_sessions_page__delete_failure,
      );
    } else {
      setState(() {
        ref.read(widget.pageProvider.notifier).reset();
        seed = const UuidV4().generate();
      });
      context.showTextSnackBar(
        context.l10n.settings_account_sessions_page__delete_success,
      );
    }
  }

  Future<void> deleteAllSessionsButCurrent() async {
    final result = await openConfirmDialog(
      context,
      title: context.l10n.settings_account_sessions_page__delete_all_title,
      content: context.l10n.settings_account_sessions_page__delete_all_hint,
    );

    if (!mounted || result != true) return;

    final response = await runWithProgress(
      'all',
      () => ref.read(provider.notifier).deleteAllSessionsButCurrent(),
    );

    if (!mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(
        context.l10n.settings_account_sessions_page__delete_all_failure,
      );
    } else {
      setState(() {
        ref.read(widget.pageProvider.notifier).reset();
        seed = const UuidV4().generate();
      });
      context.showTextSnackBar(
        context.l10n.settings_account_sessions_page__delete_all_success,
      );
    }
  }

  void handleFilterDialog() async {
    final result = await openFilterDialog();
    if (result != null) {
      ref.read(widget.pageProvider.notifier).reset();
    }
  }

  @override
  OrderBy get defaultOrderBy => .CreatedOn;

  @override
  List<OrderBy> get allowedFilters => OrderByConstants.session;
}
