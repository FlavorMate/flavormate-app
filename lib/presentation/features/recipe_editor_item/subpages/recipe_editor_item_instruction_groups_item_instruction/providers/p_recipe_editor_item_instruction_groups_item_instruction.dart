import 'package:collection/collection.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_instruction_group_dto.dart';
import 'package:flavormate/presentation/features/recipe_editor_item/subpages/recipe_editor_item_instruction_groups_item/providers/p_recipe_editor_item_instruction_groups_item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_recipe_editor_item_instruction_groups_item_instruction.g.dart';

@riverpod
class PRecipeEditorItemInstructionGroupsItemInstruction
    extends _$PRecipeEditorItemInstructionGroupsItemInstruction {
  PRecipeEditorItemInstructionGroupsItemProvider get _parentProvider =>
      pRecipeEditorItemInstructionGroupsItemProvider(
        draftId,
        instructionGroupId,
      );

  Map<String, dynamic> get _baseForm => {'id': instructionId};

  @override
  Future<RecipeDraftInstructionGroupItemDto> build(
    String draftId,
    String instructionGroupId,
    String instructionId,
  ) async {
    final previous = state.value;

    final instruction = await ref.watch(
      _parentProvider.selectAsync(
        (group) =>
            group.instructions.firstWhereOrNull((it) => it.id == instructionId),
      ),
    );

    // After deleting the instruction, its page is still open for a moment
    return instruction ?? previous ?? (throw StateError('Unknown instruction'));
  }

  Future<bool> setLabel(String label) async {
    final form = _baseForm;

    form['label'] = label.trimToNull;

    return await ref.read(_parentProvider.notifier).updateChild(form);
  }

  Future<bool> delete() async {
    final form = _baseForm;

    form['delete'] = true;

    return await ref
        .read(_parentProvider.notifier)
        .updateChild(form, retry: false);
  }
}
