import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_object.dart';
import 'package:flavormate/presentation/common/widgets/f_selection_mark.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_group.dart';
import 'package:flavormate/presentation/common/widgets/f_tile_group/f_tile_icon.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class FTile extends StatelessWidget {
  final FTextColor? foregroundColor;

  final String label;
  final String? subLabel;

  final Widget? leading;
  final Widget? trailing;

  final bool disabled;

  final VoidCallback? onTap;

  /// Whether a tap selects this row. Null for rows that do something else.
  final bool? selected;

  /// Whether only one row of the group can be selected.
  final bool isExclusive;

  const FTile({
    super.key,
    required this.label,
    this.subLabel,
    this.leading,
    this.trailing,
    this.disabled = false,
    this.foregroundColor,
    required this.onTap,
  }) : selected = null,
       isExclusive = false;

  /// A row for one of several options.
  const FTile.radio({
    super.key,
    required this.label,
    this.subLabel,
    this.foregroundColor,
    required bool this.selected,
    required this.onTap,
  }) : leading = null,
       trailing = null,
       disabled = false,
       isExclusive = true;

  /// A row that can be selected on its own. With an icon in front, the checkbox is
  /// at the end.
  const FTile.checkbox({
    super.key,
    required this.label,
    this.subLabel,
    this.leading,
    this.disabled = false,
    required bool this.selected,
    required this.onTap,
  }) : trailing = null,
       foregroundColor = null,
       isExclusive = false;

  static Widget manual({
    Key? key,
    required BuildContext context,
    required bool first,
    required bool last,
    required FTile tile,
    Color? backgroundColor,
    bool disabled = false,
  }) {
    return FTileGroup.buildTile(
      context: context,
      first: first,
      last: last,
      backgroundColor: backgroundColor,
      item: tile,
      disabled: disabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mark = _buildMark(context);

    return Row(
      spacing: PADDING,
      children: [
        ?leading ?? mark,
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              FText(
                label,
                style: .bodyLarge,
                color: disabled
                    ? .disabled
                    : (foregroundColor ?? .onPrimaryContainer),
                fontRoundness: subLabel == null ? 0 : 100,
                fontWeight: subLabel == null ? .normal : .w500,
              ),
              ?subLabel?.let(
                (it) => FText(
                  it,
                  style: .bodyMedium,
                  color: disabled
                      ? .disabled
                      : (foregroundColor ?? .onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        ?trailing ?? (leading == null ? null : mark),
      ],
    );
  }

  Widget? _buildMark(BuildContext context) {
    final selected = this.selected;
    if (selected == null) return null;

    if (!isExclusive) {
      return FSelectionMark.checkbox(selected: selected, enabled: !disabled);
    }

    // On a row with its own color, the colors of the radio button aren't readable
    if (foregroundColor != null) {
      return FTileIcon(
        icon: selected
            ? Symbols.radio_button_checked_rounded
            : Symbols.radio_button_unchecked_rounded,
        iconBackgroundColor: Colors.transparent,
        iconForegroundColor: foregroundColor!.getThemeColor(context),
      );
    }

    return FSelectionMark.radio(selected: selected);
  }
}
