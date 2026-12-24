import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/save_state/p_save_state.dart';
import 'package:flavormate/core/utils/u_debouncer.dart';
import 'package:flavormate/core/utils/u_riverpod.dart';
import 'package:flavormate/core/utils/u_validator.dart';
import 'package:flavormate/data/models/features/story_drafts/story_draft_dto.dart';
import 'package:flavormate/data/repositories/features/recipes/p_rest_recipes_id.dart';
import 'package:flavormate/data/repositories/features/story_drafts/p_rest_story_drafts_id.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_image_card.dart';
import 'package:flavormate/presentation/common/widgets/f_responsive.dart';
import 'package:flavormate/presentation/common/widgets/f_save_state.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_page.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_struct.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flavormate/presentation/features/story_editor_item/widgets/story_editor_item_recipe_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class StoryEditorItemPage extends ConsumerStatefulWidget {
  final String id;

  const StoryEditorItemPage({super.key, required this.id});

  PRestStoryDraftsIdProvider get provider =>
      pRestStoryDraftsIdProvider(storyDraftId: id);

  PSaveStateProvider get saveStateProvider => pSaveStateProvider(id);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _StoryEditorPageState();
}

class _StoryEditorPageState extends ConsumerState<StoryEditorItemPage> {
  final _scrollController = ScrollController();

  bool _ready = false;

  final _formKey = GlobalKey<FormState>();

  final _contentController = TextEditingController();
  final _contentDebouncer = UDebouncer();
  final _labelController = TextEditingController();
  final _labelDebouncer = UDebouncer();

  @override
  void initState() {
    URiverpod.listenManual(ref, widget.provider, (data) {
      if (_ready) return;
      _contentController.text = data.content ?? '';
      _labelController.text = data.label ?? '';

      _ready = true;
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _contentController.dispose();
    _contentDebouncer.dispose();
    _labelController.dispose();
    _labelDebouncer.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    // Save what was typed just before leaving. In dispose, it's too late to use ref.
    _contentDebouncer.flush();
    _labelDebouncer.flush();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    return FProviderPage(
      provider: widget.provider,
      appBarBuilder: (_, _) => FAppBar(
        scrollController: _scrollController,
        title: context.l10n.story_editor_item_page__title,
        actions: [FSaveState(provider: widget.saveStateProvider)],
      ),
      floatingActionButtonBuilder: (_, data) => M3EFab(
        size: .regular,
        onPressed: () => showPreview(context, data),
        tooltip: context.l10n.btn_continue,
        icon: const Icon(Symbols.arrow_forward_rounded),
      ),
      builder: (_, data) => FResponsive(
        controller: _scrollController,
        child: Form(
          key: _formKey,
          child: Column(
            spacing: PADDING,
            children: [
              if (data.recipe == null)
                StoryEditorItemRecipeSearch(onTap: setRecipe)
              else
                FProviderStruct(
                  provider: pRestRecipesIdProvider(data.recipe!.id),
                  builder: (_, recipe) => Stack(
                    children: [
                      FImageCard.maximized(
                        label: recipe.label,
                        coverSelector: (resolution) =>
                            recipe.cover?.url(resolution),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: FSymbolButton(
                          decoration: .new(
                            backgroundColor: .all(
                              context.colorScheme.primaryContainer,
                            ),
                            foregroundColor: .all(
                              context.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          onPressed: () => setRecipe(null),
                          label: context.l10n.btn_delete,
                          icon: const Icon(Symbols.delete_rounded),
                        ),
                      ),
                    ],
                  ),
                  onError: FEmptyMessage(
                    title: context.l10n.story_editor_item_page__recipe_on_error,
                    icon: IconConstants.errorIcon,
                  ),
                ),

              FTextFormField(
                controller: _labelController,
                label: context.l10n.story_editor_item_page__label,
                onChanged: setLabel,
                clear: () => setLabel(''),
                validators: (value) {
                  if (UValidator.isEmpty(value)) {
                    return context.l10n.validator__is_empty;
                  }

                  return null;
                },
              ),
              FTextFormField(
                controller: _contentController,
                label: context.l10n.story_editor_item_page__content,
                onChanged: setContent,
                clear: () => setContent(''),
                maxLines: null,
                validators: (value) {
                  if (UValidator.isEmpty(value)) {
                    return context.l10n.validator__is_empty;
                  }

                  return null;
                },
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
      onError: FEmptyMessage(
        title: context.l10n.story_editor_item_page__on_error,
        icon: IconConstants.errorIcon,
      ),
    );
  }

  /// The names of everything that has to be filled in before publishing.
  List<String> getMissing(BuildContext context, StoryDraftDto draft) => [
    if (draft.recipe == null) context.l10n.story_editor_item_page__recipe,
    if (UValidator.isEmpty(_labelController.text))
      context.l10n.story_editor_item_page__label,
    if (UValidator.isEmpty(_contentController.text))
      context.l10n.story_editor_item_page__content,
  ];

  Future<void> showPreview(BuildContext context, StoryDraftDto draft) async {
    // Marks the empty fields
    _formKey.currentState!.validate();

    final missing = getMissing(context, draft);
    if (missing.isNotEmpty) {
      context.showTextSnackBar(
        context.l10n.story_editor_item_page__not_complete(missing.join(', ')),
      );
      return;
    }

    // The preview shows and publishes the saved draft
    await Future.wait([_contentDebouncer.flush(), _labelDebouncer.flush()]);

    if (!context.mounted) return;
    await context.routes.storyEditorItemPreview(widget.id);
  }

  void setRecipe(String? recipe) {
    ref.read(widget.provider.notifier).setRecipe(recipe);
  }

  void setContent(String content) {
    _contentDebouncer.run(
      () => ref.read(widget.provider.notifier).setContent(content),
    );
  }

  void setLabel(String label) {
    _labelDebouncer.run(
      () => ref.read(widget.provider.notifier).setLabel(label),
    );
  }
}
