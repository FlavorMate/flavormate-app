import 'package:collection/collection.dart';
import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/data/models/features/unit/unit_dto.dart';
import 'package:flavormate/data/repositories/features/units/p_rest_units.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_struct.dart';
import 'package:flavormate/presentation/common/widgets/f_text_form_field.dart';
import 'package:material_ui/material_ui.dart';

class RecipeEditorItemIngredientGroupsItemIngredientPageUnitPicker
    extends StatelessWidget {
  final String? initialValue;

  final void Function(UnitLocalizedDto) onSelected;

  final void Function() clear;

  const RecipeEditorItemIngredientGroupsItemIngredientPageUnitPicker({
    super.key,
    required this.initialValue,
    required this.onSelected,
    required this.clear,
  });

  PRestUnitsProvider get provider => pRestUnitsProvider(pageSize: -1);

  @override
  Widget build(BuildContext context) {
    return FProviderStruct(
      provider: provider,
      builder: (_, units) => _UnitField(
        units: units.data,
        initialValue: initialValue.trimToBlank,
        onSelected: onSelected,
        clear: clear,
      ),
      onError: FEmptyMessage(
        title: context
            .l10n
            .recipe_editor_item_ingredient_groups_item_ingredient_page_unit_picker__on_error,
        icon: IconConstants.errorIcon,
      ),
    );
  }
}

class _UnitField extends StatefulWidget {
  final List<UnitLocalizedDto> units;
  final String initialValue;
  final void Function(UnitLocalizedDto) onSelected;
  final void Function() clear;

  const _UnitField({
    required this.units,
    required this.initialValue,
    required this.onSelected,
    required this.clear,
  });

  @override
  State<_UnitField> createState() => _UnitFieldState();
}

class _UnitFieldState extends State<_UnitField> {
  late final _controller = TextEditingController(text: widget.initialValue);
  final _focusNode = FocusNode();

  /// The name of the unit that was chosen last.
  late String _selected = widget.initialValue;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void deactivate() {
    // Save what was typed just before leaving
    _selectTyped();
    super.deactivate();
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<UnitLocalizedDto>(
      textEditingController: _controller,
      focusNode: _focusNode,
      displayStringForOption: (unit) => unit.labelSg,
      optionsBuilder: (textEditingValue) => textEditingValue.text.isEmpty
          ? []
          : widget.units
                .where((unit) => _matchesInput(unit, textEditingValue.text))
                .toList(),
      fieldViewBuilder: (context, controller, focusNode, _) => FTextFormField(
        controller: controller,
        label: context
            .l10n
            .recipe_editor_item_ingredient_groups_item_ingredient_page_unit_picker__title,
        focusNode: focusNode,
        clear: _clear,
      ),
      onSelected: _select,
    );
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) return;

    _selectTyped();
    // Units that don't exist can't be saved
    if (_controller.text != _selected) _controller.text = _selected;
  }

  /// Nobody has to tap a suggestion if the name or abbreviation is complete.
  void _selectTyped() {
    final input = _controller.text.trim();
    if (input == _selected) return;

    if (input.isEmpty) return _clear();

    final unit = _findUnit(input);
    if (unit != null) _select(unit);
  }

  void _select(UnitLocalizedDto unit) {
    if (unit.labelSg == _selected) return;

    _selected = unit.labelSg;
    widget.onSelected(unit);
  }

  void _clear() {
    if (_selected.isEmpty) return;

    _selected = '';
    widget.clear();
  }

  UnitLocalizedDto? _findUnit(String input) {
    bool isEqual(String? label) => label?.toLowerCase() == input.toLowerCase();

    return widget.units.firstWhereOrNull((unit) => isEqual(unit.labelSg)) ??
        widget.units.firstWhereOrNull((unit) => _labels(unit).any(isEqual));
  }

  bool _matchesInput(UnitLocalizedDto unit, String input) =>
      _labels(unit).any((label) => label.containsIgnoreCase(input));

  Iterable<String> _labels(UnitLocalizedDto unit) => [
    unit.labelSg,
    unit.labelSgAbrv,
    unit.labelPl,
    unit.labelPlAbrv,
  ].nonNulls;
}
