import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/features/story_drafts/story_draft_dto.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/repositories/features/story_drafts/p_rest_story_drafts.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_order_mixin.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_2d_table.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_lazy_table.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_state.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class StoryEditorPage extends ConsumerStatefulWidget {
  PPageableStateProvider get pageProvider => pPageableStateProvider(pageKey);

  static String get pageKey => PageableState.storyDrafts.name;

  const StoryEditorPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _StoryEditorPageState();
}

class _StoryEditorPageState extends ConsumerState<StoryEditorPage>
    with FOrderMixin, FProgressMixin {
  final ScrollController _scrollController = ScrollController();

  PRestStoryDraftsProvider get provider => pRestStoryDraftsProvider(
    StoryEditorPage.pageKey,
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
    return Scaffold(
      appBar: FAppBar(
        title: context.l10n.story_editor_page__title,
        scrollController: _scrollController,
      ),
      floatingActionButton: M3EFab(
        size: .regular,
        onPressed: () => createDraft(context),
        tooltip: context.l10n.btn_add,
        icon: FProgressIcon(
          isRunning: isRunning('create'),
          icon: const Icon(Symbols.add_rounded),
        ),
      ),
      body: SafeArea(
        child: FProviderState(
          provider: provider,
          onEmpty: FEmptyMessage(
            title: context.l10n.story_editor_page__on_empty,
            icon: IconConstants.emptyIcon,
          ),
          onError: FEmptyMessage(
            title: context.l10n.story_editor_page__on_error,
            icon: IconConstants.errorIcon,
          ),
          child: FLazyTable<StoryDraftDto>(
            key: orderKey,
            provider: provider,
            pageProvider: widget.pageProvider,
            scrollController: _scrollController,
            rowHeight: 64,
            columns: [
              FExpressiveTableColumn(
                flex: 1,
                minWidth: 64,
                header: Text(context.l10n.story_editor_page__table_label),
                cellBuilder: (context, item, rowIndex) => Text(
                  item.label ?? context.l10n.story_editor_page__table_undefined,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FExpressiveTableColumn(
                fixedWidth: 160,
                header: Text(context.l10n.story_editor_page__table_state),
                cellBuilder: (context, item, rowIndex) => Text(
                  item.isNew
                      ? context.l10n.story_editor_page__table_new
                      : context.l10n.story_editor_page__table_update,
                ),
              ),
              FExpressiveTableColumn(
                fixedWidth: 80,
                enableRowTap: false,
                alignment: Alignment.center,
                header: const SizedBox.shrink(),
                cellBuilder: (context, item, rowIndex) => FSymbolButton(
                  onPressed: () => deleteDraft(context, item.id),
                  icon: FProgressIcon(
                    isRunning: isRunning(item.id),
                    icon: Icon(
                      Symbols.delete_rounded,
                      color: context.colorScheme.error,
                    ),
                  ),
                  label: MaterialLocalizations.of(
                    context,
                  ).deleteButtonTooltip,
                ),
              ),
            ],
            onRowTap: (index, item) => openDraft(context, true, item.id),
          ),
        ),
      ),
    );
  }

  Future<void> createDraft(BuildContext context) async {
    final response = await runWithProgress(
      'create',
      () => ref.read(provider.notifier).createDraft(),
    );

    if (!context.mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(
        context.l10n.story_editor_page__create_error,
      );
    } else {
      openDraft(context, true, response.data!);
    }
  }

  Future<void> deleteDraft(
    BuildContext context,
    String id,
  ) async {
    final confirmation = await openConfirmDialog(
      context,
      title: context.l10n.story_editor_page__delete_draft,
    );

    if (!context.mounted || confirmation != true) return;

    final response = await runWithProgress(
      id,
      () => ref.read(provider.notifier).deleteDraft(id),
    );

    if (!context.mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(context.l10n.common__save_on_error);
    }
  }

  void openDraft(BuildContext context, bool? value, String id) {
    if (value != true) return;

    if (!context.mounted) return;
    context.routes.storyEditorItem(id);
  }

  @override
  OrderBy get defaultOrderBy => .CreatedOn;
}
