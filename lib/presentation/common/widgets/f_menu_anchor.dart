import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_icon.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class FMenuAnchor extends StatelessWidget {
  final List<M3EMenuEntry> children;

  /// Whether the chosen action is still running.
  final bool isRunning;

  const FMenuAnchor({
    super.key,
    this.isRunning = false,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return M3EMenu.entries(
      anchorBuilder: (_, open) => FSymbolButton(
        label: MaterialLocalizations.of(context).showMenuTooltip,
        icon: FProgressIcon(
          isRunning: isRunning,
          icon: const Icon(Symbols.more_vert_rounded),
        ),
        onPressed: open,
      ),
      entries: children,
    );
  }
}
