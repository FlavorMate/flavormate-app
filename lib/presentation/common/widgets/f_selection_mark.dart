import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// The checkbox or radio button of a row that is tapped as a whole.
///
/// It doesn't react to anything itself. The row has to announce its state.
class FSelectionMark extends StatelessWidget {
  /// As large as `FTileIcon`, so that rows have the same height.
  static const double _size = 40;

  final bool selected;
  final bool enabled;
  final bool _isRadio;

  const FSelectionMark.checkbox({
    super.key,
    required this.selected,
    this.enabled = true,
  }) : _isRadio = false;

  const FSelectionMark.radio({
    super.key,
    required this.selected,
    this.enabled = true,
  }) : _isRadio = true;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox.square(
          dimension: _size,
          child: _isRadio
              ? M3ERadio<bool>(
                  value: true,
                  groupValue: selected,
                  focusable: false,
                  onChanged: enabled ? (_) {} : null,
                )
              : M3ECheckbox(
                  value: selected,
                  focusable: false,
                  onChanged: enabled ? (_) {} : null,
                ),
        ),
      ),
    );
  }
}
