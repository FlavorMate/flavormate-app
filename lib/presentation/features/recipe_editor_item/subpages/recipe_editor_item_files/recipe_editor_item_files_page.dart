import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_list.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_file_dto.dart';
import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts_id.dart';
import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts_id_files.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sliver_grid.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_content_image_card.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_builder.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemFilesPage extends ConsumerStatefulWidget {
  final String draftId;

  const RecipeEditorItemFilesPage({super.key, required this.draftId});

  PRestRecipeDraftsIdProvider get draftProvider =>
      pRestRecipeDraftsIdProvider(draftId);

  /// All photos in the order chosen by the user.
  PRestRecipeDraftsIdFilesProvider get provider =>
      pRestRecipeDraftsIdFilesProvider(
        pageProviderId: PageableState.unused.name,
        recipeDraftId: draftId,
        pageSize: -1,
      );

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemFilesPageState();
}

class _RecipeEditorItemFilesPageState
    extends ConsumerState<RecipeEditorItemFilesPage> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coverId = ref.watch(
      widget.draftProvider.select((it) => it.value?.cover?.id),
    );

    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.recipe_editor_item_files_page__title,
        actions: [
          FProgress(
            provider: widget.provider,
            color: context.colorScheme.onSurface,
            optional: true,
            getProgress: (data) => data.data.isEmpty ? 0 : 1,
          ),
        ],
      ),
      floatingActionButton: M3EFab(
        size: .regular,
        onPressed: () => addImage(),
        icon: const Icon(Symbols.add_rounded),
      ),
      body: SafeArea(
        child: FProviderBuilder(
          provider: widget.provider,
          onError: FEmptyMessage(
            title: context.l10n.recipe_editor_item_files_page__on_error,
            icon: IconConstants.errorIcon,
          ),
          onEmpty: FEmptyMessage(
            title: context.l10n.recipe_editor_item_files_page__on_empty,
            icon: IconConstants.emptyIcon,
          ),
          builder: (allFiles) {
            final allUrls = allFiles.data
                .map((it) => it.url(.Original))
                .toList();

            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                FConstrainedBoxSliver(
                  maxWidth: FBreakpoint.mdValue,
                  padding: const .all(PADDING),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      FPageIntroductionSliver(
                        shape: ShapeConstants.editor,
                        icon: Symbols.photo_library_rounded,
                        description: context
                            .l10n
                            .recipe_editor_item_files_page__description,
                      ),

                      const FSizedBoxSliver(height: PADDING),

                      FSliverGrid(
                        provider: widget.provider,
                        rowHeight: FContentImageCard.HEIGHT,
                        itemBuilder:
                            (
                              item, {
                              required index,
                              required topLeft,
                              required topRight,
                              required bottomLeft,
                              required bottomRight,
                            }) => FContentImageCard(
                              key: ValueKey(item.id),
                              imageSelector: item.url,
                              onTap: () => context.showFullscreenImage(
                                urls: allUrls,
                                index: index,
                              ),
                              topLeft: topLeft,
                              topRight: topRight,
                              bottomLeft: bottomLeft,
                              bottomRight: bottomRight,
                              children: [
                                if (item.id == coverId)
                                  const Positioned(
                                    top: PADDING / 2,
                                    left: PADDING / 2,
                                    child: _CoverBadge(),
                                  ),
                                Positioned(
                                  top: PADDING / 2,
                                  right: PADDING / 2,
                                  child: _FileMenu(
                                    isCover: item.id == coverId,
                                    index: index,
                                    length: allFiles.data.length,
                                    setCover: (isCover) =>
                                        setCover(isCover ? item.id : null),
                                    move: (newIndex) => moveImage(
                                      allFiles.data,
                                      index,
                                      newIndex,
                                    ),
                                    delete: () => deleteImage(item.id),
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ],
                  ),
                ),
                const FSizedBoxSliver(height: PADDING),
                const FSizedBoxSliver(height: kFabHeight),
              ],
            );
          },
        ),
      ),
    );
  }

  void addImage() async {
    final XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (image == null || !context.mounted) return;

    final fileLength = await image.length();
    final fileSize = fileLength / 1024 / 1024;

    if (!mounted) return;

    if (fileSize >= 10) {
      context.showTextSnackBar(
        context.l10n.recipe_editor_item_files_page__file_add_too_large,
      );
      return;
    }

    context.showLoadingDialog(hint: true);

    final response = await ref.read(widget.provider.notifier).addImage(image);

    if (!mounted) return;
    context.pop();

    if (response.hasError) {
      context.showTextSnackBar(
        context.l10n.recipe_editor_item_files_page__file_add_on_error,
      );
    } else {
      context.showTextSnackBar(
        context.l10n.recipe_editor_item_files_page__file_add_on_success,
      );
    }
  }

  void deleteImage(
    String id,
  ) async {
    final result = await openConfirmDialog(
      context,
      title: context.l10n.recipe_editor_item_files_page__delete,
    );

    if (!mounted || result != true) return;
    context.showLoadingDialog();

    final response = await ref.read(widget.provider.notifier).deleteImage(id);

    if (!mounted) return;
    context.pop();

    if (response.hasError) {
      context.showTextSnackBar(
        context.l10n.recipe_editor_item_files_page__file_delete_on_error,
      );
    } else {
      context.showTextSnackBar(
        context.l10n.recipe_editor_item_files_page__file_delete_on_success,
      );
    }
  }

  Future<void> setCover(String? id) {
    return _save(() => ref.read(widget.draftProvider.notifier).setCover(id));
  }

  Future<void> moveImage(
    List<RecipeDraftFileDto> files,
    int oldIndex,
    int newIndex,
  ) {
    final ids = files.map((it) => it.id).toList().swapItems(oldIndex, newIndex);

    return _save(() => ref.read(widget.provider.notifier).setOrder(ids));
  }

  /// If saving fails, `PSaveState` shows a message.
  Future<void> _save(Future<bool> Function() change) async {
    context.showLoadingDialog();

    await change();

    // Wait for the new data, because the next change is based on it
    if (mounted) {
      await Future.wait([
        ref.read(widget.provider.future),
        ref.read(widget.draftProvider.future),
      ]).then((_) {}, onError: (_) {});
    }

    if (!mounted) return;
    context.pop();
  }
}

class _CoverBadge extends StatelessWidget {
  const _CoverBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colorScheme.primaryContainer,
        borderRadius: .circular(PADDING),
      ),
      child: Padding(
        padding: const .symmetric(
          horizontal: PADDING * 0.75,
          vertical: PADDING / 4,
        ),
        child: FText(
          context.l10n.recipe_editor_item_files_page__cover,
          style: .bodyMedium,
          color: .onPrimaryContainer,
        ),
      ),
    );
  }
}

class _FileMenu extends StatelessWidget {
  final bool isCover;

  final int index;
  final int length;

  final void Function(bool isCover) setCover;
  final void Function(int newIndex) move;
  final VoidCallback delete;

  const _FileMenu({
    required this.isCover,
    required this.index,
    required this.length,
    required this.setCover,
    required this.move,
    required this.delete,
  });

  @override
  Widget build(BuildContext context) {
    return M3EMenu.entries(
      anchorBuilder: (_, open) => M3EIconButton(
        variant: .standard,
        decoration: .new(
          backgroundColor: .all(context.colorScheme.primaryContainer),
        ),
        onPressed: open,
        icon: const Icon(Symbols.more_vert_rounded),
      ),
      entries: [
        M3EMenuEntry(
          leading: Icon(
            isCover ? Symbols.hdr_auto_rounded : Symbols.star_rounded,
          ),
          label: isCover
              ? context.l10n.recipe_editor_item_files_page__reset_cover
              : context.l10n.recipe_editor_item_files_page__set_cover,
          onPressed: () => setCover(!isCover),
        ),
        if (index > 1)
          M3EMenuEntry(
            leading: const Icon(Symbols.first_page_rounded),
            label: context.l10n.recipe_editor_item_files_page__move_start,
            onPressed: () => move(0),
          ),
        if (index > 0)
          M3EMenuEntry(
            leading: const Icon(Symbols.arrow_back_rounded),
            label: context.l10n.recipe_editor_item_files_page__move_forward,
            onPressed: () => move(index - 1),
          ),
        if (index < length - 1)
          M3EMenuEntry(
            leading: const Icon(Symbols.arrow_forward_rounded),
            label: context.l10n.recipe_editor_item_files_page__move_back,
            onPressed: () => move(index + 1),
          ),
        M3EMenuEntry(
          leading: const Icon(Symbols.delete_rounded),
          label: context.l10n.btn_delete,
          onPressed: delete,
          isDestructive: true,
        ),
      ],
    );
  }
}
