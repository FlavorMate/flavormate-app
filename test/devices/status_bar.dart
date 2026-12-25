import 'package:material_ui/material_ui.dart';

/// Draws the symbols of the status bar on top of the app, like a real device.
class StatusBar extends StatelessWidget {
  final double height;
  final Widget image;
  final Widget child;

  const StatusBar({
    super.key,
    required this.height,
    required this.image,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.only(top: height);

    return Stack(
      fit: .expand,
      children: [
        MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(padding: padding, viewPadding: padding),
          child: child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: height,
          child: IgnorePointer(child: image),
        ),
      ],
    );
  }
}
