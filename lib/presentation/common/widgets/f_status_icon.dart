import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Shows whether something applies. For something that can be changed, use a
/// checkbox.
class FStatusIcon extends StatelessWidget {
  final bool active;

  const FStatusIcon({super.key, required this.active});

  @override
  Widget build(BuildContext context) {
    return active
        ? const Icon(Symbols.check_circle_rounded, fill: 1)
        : const Icon(Symbols.circle_rounded);
  }
}
