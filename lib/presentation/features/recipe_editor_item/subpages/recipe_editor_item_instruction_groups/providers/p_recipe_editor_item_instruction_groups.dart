import 'package:collection/collection.dart';
import 'package:flavormate/core/extensions/e_list.dart';
import 'package:flavormate/core/riverpod/pending_order/pending_order.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_instruction_group_dto.dart';
import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts_id.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'p_recipe_editor_item_instruction_groups.g.dart';

@riverpod
class PRecipeEditorItemInstructionGroups
    extends _$PRecipeEditorItemInstructionGroups {
  PRestRecipeDraftsIdProvider get _parentProvider =>
      pRestRecipeDraftsIdProvider(draftId);

  final _order = PendingOrder();

  @override
  Future<List<RecipeDraftInstructionGroupDto>> build(String draftId) async {
    final groups = await ref.watch(
      _parentProvider.selectAsync((data) => data.instructionGroups),
    );

    return _order.apply(groups.sortedBy((v) => v.index), (it) => it.id);
  }

  /// Returns the id, or null if saving failed.
  Future<String?> createGroup() async {
    final id = const Uuid().v4();
    final index = state.value!.length;

    final form = {
      'instructionGroups': [
        {'id': id, 'index': index},
      ],
    };

    final saved = await ref
        .read(_parentProvider.notifier)
        .setForm(form, retry: false);

    return saved ? id : null;
  }

  /// Shows the new order immediately and saves it in the background. If that fails,
  /// the last saved order returns.
  Future<bool> reorder(int oldIndex, int newIndex) async {
    final groups = [...state.value!].swapItems(oldIndex, newIndex);
    state = AsyncData(groups);

    final form = {
      'instructionGroups': groups
          .mapIndexed((index, item) => {'id': item.id, 'index': index})
          .toList(),
    };

    final parent = ref.read(_parentProvider.notifier);

    return await _order.save(
      groups.map((it) => it.id).toList(),
      save: () => parent.setForm(form, retry: false),
      undo: () {
        if (ref.mounted) ref.invalidateSelf();
      },
    );
  }

  Future<bool> updateChild(
    Map<String, dynamic> childForm, {
    bool retry = true,
  }) async {
    return await ref.read(_parentProvider.notifier).setForm({
      'instructionGroups': [childForm],
    }, retry: retry);
  }
}
