import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/utils/u_debouncer.dart';
import 'package:flavormate/core/utils/u_riverpod.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress.dart';
import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_responsive.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_instruction_groups_item_instruction/providers/p_recipe_editor_item_instruction_groups_item_instruction.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/widgets/recipe_editor_item_loading_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemInstructionGroupsItemInstructionPage
    extends ConsumerStatefulWidget {
  const RecipeEditorItemInstructionGroupsItemInstructionPage({
    super.key,
    required this.draftId,
    required this.instructionGroupId,
    required this.instructionId,
  });

  final String draftId;
  final String instructionGroupId;
  final String instructionId;

  PRecipeEditorItemInstructionGroupsItemInstructionProvider get provider =>
      pRecipeEditorItemInstructionGroupsItemInstructionProvider(
        draftId,
        instructionGroupId,
        instructionId,
      );

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _RecipeEditorItemInstructionGroupsItemInstructionPageState();
}

class _RecipeEditorItemInstructionGroupsItemInstructionPageState
    extends ConsumerState<RecipeEditorItemInstructionGroupsItemInstructionPage>
    with FProgressMixin {
  bool _ready = false;

  final _labelController = TextEditingController();
  final _labelDebouncer = UDebouncer();

  @override
  void initState() {
    URiverpod.listenManual(ref, widget.provider, (data) {
      if (_ready) return;

      _labelController.text = data.label ?? '';

      _ready = true;
    });

    super.initState();
  }

  @override
  void deactivate() {
    // Save what was typed just before leaving. In dispose, it's too late to use ref.
    _labelDebouncer.flush();
    super.deactivate();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _labelDebouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.provider);
    if (!_ready) {
      return RecipeEditorItemLoadingPage(state: state);
    } else {
      return Scaffold(
        appBar: FAppBar(
          scrollController: null,
          title: context
              .l10n
              .recipe_editor_item_instruction_groups_item_instruction_page__title,
          actions: [
            FProgress(
              provider: widget.provider,
              color: context.colorScheme.onSurface,
              getProgress: (ingredient) => ingredient.validPercent,
            ),
            FSymbolButton(
              onPressed: deleteInstruction,
              label: context.l10n.btn_delete,
              icon: FProgressIcon(
                isRunning: isRunning('delete'),
                icon: Icon(
                  Symbols.delete_rounded,
                  color: context.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: FFixedResponsive(
            child: Column(
              spacing: PADDING,
              children: [
                Expanded(
                  child: FTextFormField(
                    controller: _labelController,
                    suffix: const SizedBox.shrink(),
                    label: context
                        .l10n
                        .recipe_editor_item_instruction_groups_item_instruction_page__label,
                    onChanged: setLabel,
                    maxLines: null,
                    expands: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  void setLabel(String input) {
    _labelDebouncer.run(() {
      ref.read(widget.provider.notifier).setLabel(input);
    });
  }

  void deleteInstruction() async {
    final response = await openConfirmDialog(
      context,
      title: context
          .l10n
          .recipe_editor_item_instruction_groups_item_instruction_page__delete,
    );

    if (response != true || !mounted) return;
    // Saving a pending change would create the deleted item again
    _labelDebouncer.cancel();

    final deleted = await runWithProgress(
      'delete',
      () => ref.read(widget.provider.notifier).delete(),
    );

    if (!mounted || deleted == null) return;
    if (deleted) context.pop();
  }
}
