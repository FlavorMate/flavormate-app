import 'dart:math';

import 'package:flavormate/presentation/common/widgets/f_click_cursor.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// An [M3EChip] that can also just show something.
///
/// Without an action, [M3EChip] looks disabled. It also doesn't grow with the text
/// size of the device and is lower than the 48 that Material recommends for taps.
class FChip extends StatelessWidget {
  static const double _tapHeight = 48;

  /// Of `labelLarge`, which the text of a chip uses.
  static const double _lineHeight = 20;

  final String label;
  final Widget? leading;
  final M3EChipType type;

  /// Only for [M3EChipType.filter].
  final bool selected;

  /// Without it, the chip cannot be tapped.
  final VoidCallback? onPressed;

  const FChip({
    super.key,
    required this.label,
    this.leading,
    this.onPressed,
  }) : type = .assist,
       selected = false;

  /// Without [leading], a check mark shows whether it is [selected].
  const FChip.filter({
    super.key,
    required this.label,
    this.leading,
    required this.selected,
    required VoidCallback this.onPressed,
  }) : type = .filter;

  @override
  Widget build(BuildContext context) {
    final theme = M3ETheme.of(context);
    final textHeight = MediaQuery.textScalerOf(context).scale(_lineHeight);
    final height = max(theme.chipTheme.height, textHeight + 8);

    final chip = M3ETheme(
      data: theme.copyWith(chipTheme: theme.chipTheme.copyWith(height: height)),
      child: M3EChip(
        label: label,
        leading:
            leading ?? (selected ? const Icon(Symbols.check_rounded) : null),
        type: type,
        selected: selected,
        onPressed: onPressed ?? () {},
      ),
    );

    if (onPressed == null) {
      return Semantics(
        container: true,
        label: label,
        child: ExcludeSemantics(
          child: ExcludeFocus(
            child: IgnorePointer(
              // The whole text matters, as nothing else shows it
              child: FittedBox(fit: .scaleDown, child: chip),
            ),
          ),
        ),
      );
    }

    return FClickCursor(
      child: GestureDetector(
        behavior: .opaque,
        excludeFromSemantics: true,
        onTap: onPressed,
        child: Padding(
          padding: .symmetric(vertical: max(0, (_tapHeight - height) / 2)),
          child: chip,
        ),
      ),
    );
  }
}
