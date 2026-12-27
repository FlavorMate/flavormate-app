import 'package:flavormate/presentation/common/widgets/f_input_type/f_input_type_aware_app.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class FScrollable extends StatefulWidget {
  final Widget child;
  final Axis axis;

  const FScrollable({super.key, required this.child, this.axis = .horizontal});

  @override
  State<StatefulWidget> createState() => _FScrollableState();
}

class _FScrollableState extends State<FScrollable> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (FInputTypeAwareApp.of(context).isMouse) {
      return M3EScrollbar.interactive(
        controller: _controller,
        axis: widget.axis,
        isFadeEnabled: false,
        onThumbDrag: _scrollTo,
        onTrackPress: _scrollTo,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildChild(),
        ),
      );
    } else {
      return _buildChild();
    }
  }

  /// From 0 at the start to 1 at the end.
  void _scrollTo(double fraction) =>
      _controller.jumpTo(fraction * _controller.position.maxScrollExtent);

  Widget _buildChild() {
    return SingleChildScrollView(
      controller: _controller,
      scrollDirection: widget.axis,
      child: widget.child,
    );
  }
}
