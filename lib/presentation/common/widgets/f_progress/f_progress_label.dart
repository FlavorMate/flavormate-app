import 'package:flavormate/presentation/common/widgets/f_progress/f_progress_ring.dart';
import 'package:material_ui/material_ui.dart';

/// The label of a button without an icon. Shows the progress in its place while its
/// action is running. The button keeps its size.
class FProgressLabel extends StatelessWidget {
  static const double _ringSize = 24;

  final bool isRunning;
  final String label;

  const FProgressLabel({
    super.key,
    required this.isRunning,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;

    return Stack(
      alignment: .center,
      children: [
        Opacity(
          opacity: isRunning ? 0 : 1,
          alwaysIncludeSemantics: true,
          child: Text(label),
        ),
        if (isRunning)
          Positioned.fill(
            // May be higher than the label
            child: OverflowBox(
              minWidth: 0,
              minHeight: 0,
              maxWidth: _ringSize,
              maxHeight: _ringSize,
              child: FProgressRing(size: _ringSize, color: style.color),
            ),
          ),
      ],
    );
  }
}
