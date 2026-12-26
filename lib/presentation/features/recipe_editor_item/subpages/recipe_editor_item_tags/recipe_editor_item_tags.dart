import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/constants/shape_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/presentation/common/slivers/f_constrained_box_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_page_introduction_sliver.dart';
import 'package:flavormate/presentation/common/slivers/f_sized_box_sliver.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_click_cursor.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_struct.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flavormate/presentation/common/widgets/f_wrap.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_tags/providers/p_recipe_editor_item_tags.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemTagsPage extends ConsumerStatefulWidget {
  final String draftId;

  const RecipeEditorItemTagsPage({super.key, required this.draftId});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemTagsPageState();

  PRecipeEditorItemTagsProvider get provider =>
      pRecipeEditorItemTagsProvider(draftId);
}

class _RecipeEditorItemTagsPageState
    extends ConsumerState<RecipeEditorItemTagsPage> {
  final _scrollController = ScrollController();

  final _formKey = GlobalKey<FormState>();
  final _tagController = TextEditingController();

  /// Tags that are being saved. The provider only knows them after that.
  List<String>? _changedTags;
  int _saving = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: FAppBar(
        scrollController: _scrollController,
        title: context.l10n.recipe_editor_item_tags__title,
        actions: [
          FProgress(
            provider: widget.provider,
            color: context.colorScheme.onSurface,
            optional: true,
            getProgress: (tags) => tags.isNotEmpty ? 1 : 0,
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            FConstrainedBoxSliver(
              maxWidth: FBreakpoint.smValue,
              padding: const .all(PADDING),
              sliver: SliverMainAxisGroup(
                slivers: [
                  FPageIntroductionSliver(
                    shape: ShapeConstants.editor,
                    icon: Symbols.sell_rounded,
                    description:
                        context.l10n.recipe_editor_item_tags__description,
                  ),

                  const FSizedBoxSliver(height: PADDING),

                  SliverToBoxAdapter(
                    child: Form(
                      key: _formKey,
                      child: FTextFormField(
                        controller: _tagController,
                        label: context.l10n.recipe_editor_item_tags__add_tag,
                        // Keeps the focus in the text field, as the button is
                        // only there while it has the focus
                        suffix: ExcludeFocus(
                          child: FSymbolButton(
                            onPressed: addTag,
                            label: context.l10n.btn_add,
                            icon: const Icon(Symbols.add_rounded),
                          ),
                        ),
                        onFieldSubmitted: (_) => addTag(),
                        // Keeps the focus to add the next tag
                        onEditingComplete: _tagController.clearComposing,
                        validators: (input) =>
                            UValidatorPresets.isNotEmpty(context, input),
                      ),
                    ),
                  ),

                  const FSizedBoxSliver(height: PADDING),

                  SliverToBoxAdapter(
                    child: FProviderStruct(
                      provider: widget.provider,
                      builder: (_, data) => FWrap(
                        children: [
                          for (final tag in _changedTags ?? data)
                            FClickCursor(
                              child: M3EChip(
                                type: .input,
                                label: ('#$tag'),
                                onDeleted: () => deleteTag(tag),
                              ),
                            ),
                        ],
                      ),
                      onError: FEmptyMessage(
                        title: context.l10n.recipe_editor_item_tags__on_error,
                        icon: IconConstants.errorIcon,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String>? get _tags => _changedTags ?? ref.read(widget.provider).value;

  void addTag() {
    if (!_formKey.currentState!.validate()) return;

    final tags = _tags;
    if (tags == null) return;

    final tag = _tagController.text.toLowerCase();
    if (!tags.contains(tag)) saveTags([...tags, tag]);

    _tagController.clear();
  }

  void deleteTag(String tag) {
    final tags = _tags;
    if (tags == null) return;

    saveTags(tags.where((it) => it != tag).toList());
  }

  /// If saving fails, `PSaveState` shows a message.
  Future<void> saveTags(List<String> tags) async {
    setState(() => _changedTags = tags);

    _saving++;
    await ref.read(widget.provider.notifier).setTags(tags);

    // Wait for the reloaded draft, otherwise the old tags would appear for a moment
    if (mounted) {
      await ref
          .read(widget.provider.notifier)
          .waitForReload()
          .onError((_, _) {});
    }
    _saving--;

    if (mounted && _saving == 0) setState(() => _changedTags = null);
  }
}
