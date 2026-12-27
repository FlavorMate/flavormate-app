import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/save_state/p_save_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FSaveState extends ConsumerWidget {
  final PSaveStateProvider provider;

  const FSaveState({super.key, required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = context.colorScheme.onSurface;

    return SizedBox(
      width: 40,
      child: switch (ref.watch(provider)) {
        .saved => _SavedIcon(color: color),
        .saving => Icon(Symbols.save_clock_rounded, color: color),
        .failed => Icon(
          Symbols.sync_problem_rounded,
          color: context.colorScheme.error,
        ),
      },
    );
  }
}

/// A disk with a check mark in its corner, to match [Symbols.save_clock_rounded].
/// The symbols don't include one.
class _SavedIcon extends StatelessWidget {
  static const double _size = 24;
  static const double _checkSize = 12;

  final Color color;

  const _SavedIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          clipBehavior: .none,
          children: [
            ClipPath(
              clipper: const _CornerClipper(),
              child: Icon(Symbols.save_rounded, size: _size, color: color),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Icon(
                Symbols.check_rounded,
                size: _checkSize,
                weight: 700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cuts a circle for the check mark out of the disk. The background can change its
/// color, so it can't be painted over.
class _CornerClipper extends CustomClipper<Path> {
  const _CornerClipper();

  @override
  Path getClip(Size size) => Path.combine(
    .difference,
    Path()..addRect(Offset.zero & size),
    Path()..addOval(
      Rect.fromCircle(
        center: size.bottomRight(Offset.zero) - const Offset(6, 6),
        radius: 7,
      ),
    ),
  );

  @override
  bool shouldReclip(_CornerClipper oldClipper) => false;
}
