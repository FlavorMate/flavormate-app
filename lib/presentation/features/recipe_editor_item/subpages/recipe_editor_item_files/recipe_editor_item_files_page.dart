import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/pageable_state/pageable_state.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/settings/p_settings_image_mode.dart';
import 'package:flavormate/core/utils/u_image.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_file_dto.dart';
import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts_id.dart';
import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts_id_files.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_image/f_image.dart';
import 'package:flavormate/presentation/common/widgets/f_photo_hero.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_builder.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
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
        tooltip: context.l10n.btn_add,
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

                      SliverReorderableList(
                        itemCount: allFiles.data.length,
                        onReorderItem: reorder,
                        proxyDecorator: (child, _, _) =>
                            _DraggedScope(child: child),
                        itemBuilder: (context, index) {
                          final file = allFiles.data[index];
                          return _FileTile(
                            key: ValueKey(file.id),
                            file: file,
                            isCover: file.id == coverId,
                            index: index,
                            length: allFiles.data.length,
                            onTap: () => context.showFullscreenImage(
                              urls: allUrls,
                              index: index,
                            ),
                            setCover: (isCover) =>
                                setCover(isCover ? file.id : null),
                            move: (newIndex) => reorder(index, newIndex),
                            delete: () => deleteImage(file.id),
                          );
                        },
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
      context.showErrorSnackBar(
        context.l10n.recipe_editor_item_files_page__file_add_too_large,
      );
      return;
    }

    context.showLoadingDialog(hint: true);

    final response = await ref.read(widget.provider.notifier).addImage(image);

    if (!mounted) return;
    context.pop();

    if (response.hasError) {
      context.showErrorSnackBar(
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
      context.showErrorSnackBar(
        context.l10n.recipe_editor_item_files_page__file_delete_on_error,
      );
    } else {
      context.showTextSnackBar(
        context.l10n.recipe_editor_item_files_page__file_delete_on_success,
      );
    }
  }

  /// If saving fails, `PSaveState` shows a message.
  Future<void> setCover(String? id) async {
    context.showLoadingDialog();

    await ref.read(widget.draftProvider.notifier).setCover(id);

    if (!mounted) return;
    context.pop();
  }

  /// If saving fails, `PSaveState` shows a message.
  void reorder(int oldIndex, int newIndex) {
    ref.read(widget.provider.notifier).reorder(oldIndex, newIndex);
  }
}

/// Marks the row that is currently dragged.
class _DraggedScope extends InheritedWidget {
  const _DraggedScope({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DraggedScope>() != null;

  @override
  bool updateShouldNotify(_DraggedScope oldWidget) => false;
}

/// A photo as a row of a segmented M3E list.
class _FileTile extends ConsumerWidget {
  final RecipeDraftFileDto file;
  final bool isCover;

  final int index;
  final int length;

  final VoidCallback onTap;
  final void Function(bool isCover) setCover;
  final void Function(int newIndex) move;
  final VoidCallback delete;

  const _FileTile({
    super.key,
    required this.file,
    required this.isCover,
    required this.index,
    required this.length,
    required this.onTap,
    required this.setCover,
    required this.move,
    required this.delete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = M3ETheme.of(context);
    final listTheme = theme.listTheme;
    final itemTheme = listTheme.item;

    final dragged = _DraggedScope.of(context);
    final dragRadius = BorderRadius.circular(
      listTheme.reorder.resolvedDragRadius(listTheme),
    );

    final resolution = UImage.getResolution(
      ref,
      context,
      ref.watch(pSettingsImageModeProvider),
      itemTheme.leadingImageSize,
    );

    final row = M3EListRowSurface(
      radius: dragged
          ? dragRadius
          : calculateCardRadius(
              position: calculateCardPosition(index, length),
              outerRadius: listTheme.cardList.outerRadius,
              innerRadius: listTheme.cardList.innerRadius,
            ),
      color: dragged
          ? listTheme.reorder.resolvedDragColor(theme.colorScheme)
          : theme.colorScheme.surfaceContainer,
      elevation: 0,
      minHeight: itemTheme.twoLineHeight,
      onTap: onTap,
      child: Padding(
        padding: .only(
          left: itemTheme.horizontalPadding,
          top: itemTheme.verticalPadding,
          bottom: itemTheme.verticalPadding,
          // The drag handle has its own padding
          right: itemTheme.horizontalPadding - _DragHandle.padding,
        ),
        child: Row(
          children: [
            M3EListImage(
              child: FPhotoHero(
                photo: file.url(.Original),
                preview: file.url(resolution),
                borderRadius: .circular(PADDING / 2),
                child: FImage(imageSrc: file.url(resolution), type: .secure),
              ),
            ),
            SizedBox(width: itemTheme.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                spacing: PADDING / 4,
                children: [
                  Text(
                    context.l10n.recipe_editor_item_files_page__photo(
                      index + 1,
                    ),
                    style: itemTheme.headlineStyle(
                      theme.typeScale,
                      theme.colorScheme,
                    ),
                  ),
                  if (isCover) const _CoverBadge(),
                ],
              ),
            ),
            _FileMenu(
              isCover: isCover,
              index: index,
              length: length,
              setCover: setCover,
              move: move,
              delete: delete,
            ),
            _DragHandle(index: index),
          ],
        ),
      ),
    );

    return Padding(
      padding: .only(
        bottom: index == length - 1 ? 0 : listTheme.cardList.gap,
      ),
      child: Material(
        type: dragged ? .canvas : .transparency,
        color: Colors.transparent,
        elevation: dragged ? listTheme.reorder.dragElevation : 0,
        shadowColor: context.colorScheme.shadow,
        borderRadius: dragRadius,
        child: row,
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  static const double padding = 12;

  final int index;

  const _DragHandle({required this.index});

  @override
  Widget build(BuildContext context) {
    return ReorderableDragStartListener(
      index: index,
      child: const MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: Padding(
          padding: .all(padding),
          child: Icon(Symbols.reorder_rounded),
        ),
      ),
    );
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
      // Otherwise, the label would become part of the row
      anchorBuilder: (_, open) => MergeSemantics(
        child: FSymbolButton(
          showTooltip: false,
          label: MaterialLocalizations.of(context).showMenuTooltip,
          onPressed: open,
          icon: const Icon(Symbols.more_vert_rounded),
        ),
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
        if (index > 0)
          M3EMenuEntry(
            leading: const Icon(Symbols.arrow_upward_rounded),
            label: context.l10n.recipe_editor_item_files_page__move_forward,
            onPressed: () => move(index - 1),
          ),
        if (index < length - 1)
          M3EMenuEntry(
            leading: const Icon(Symbols.arrow_downward_rounded),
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
