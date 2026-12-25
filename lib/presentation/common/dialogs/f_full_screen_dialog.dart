import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flutter/services.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// Covers the whole screen. Has a button for closing it at the start of its header
/// and the main action at the end.
///
/// Open it with [openFullScreenDialog].
class FFullScreenDialog extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final Widget body;
  final Widget? bottomNavigationBar;
  final ScrollController? scrollController;

  const FFullScreenDialog({
    super.key,
    required this.title,
    this.actions,
    required this.body,
    this.bottomNavigationBar,
    this.scrollController,
  });

  /// Whether there is too little space for a normal dialog.
  static bool isNeeded(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width < FBreakpoint.smValue || size.height < _minHeight;
  }

  /// Below this, a normal dialog has hardly any space left for its content.
  static const _minHeight = 480.0;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: FAppBar(
          title: title,
          scrollController: scrollController,
          isDialog: true,
          actions: actions,
        ),
        body: SafeArea(child: body),
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}

/// Opens a [FFullScreenDialog], which slides up from the bottom.
///
/// With [isAdaptive], [builder] returns a normal dialog if there is enough space,
/// see [FFullScreenDialog.isNeeded]. That one appears in its place.
Future<T?> openFullScreenDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isAdaptive = false,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    _FullScreenDialogRoute(
      builder: builder,
      isAdaptive: isAdaptive,
      barrierColor: M3ETheme.of(
        context,
      ).dialogTheme.scrimColor(M3ETheme.of(context).colorScheme),
    ),
  );
}

class _FullScreenDialogRoute<T> extends RawDialogRoute<T> {
  final bool isAdaptive;

  /// Leaves as fast as it came. The same curve would start very slowly.
  late final _position = CurvedAnimation(
    parent: animation!,
    curve: FSpring.spatialCalm,
    reverseCurve: FSpring.spatialCalm.flipped,
  );

  _FullScreenDialogRoute({
    required WidgetBuilder builder,
    required this.isAdaptive,
    required super.barrierColor,
  }) : super(
         // Otherwise, a second tap closes it while it slides in
         barrierDismissible: false,
         transitionDuration: FSpring.spatialCalm.duration,
         pageBuilder: (context, _, _) => _EscapeCloses(child: builder(context)),
       );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (isAdaptive && !FFullScreenDialog.isNeeded(context)) {
      return FadeTransition(
        opacity: _position,
        child: ScaleTransition(
          scale: _position.drive(
            Tween(
              begin: M3ETheme.of(context).dialogTheme.entranceScale,
              end: 1,
            ),
          ),
          child: child,
        ),
      );
    }

    return SlideTransition(
      position: _position.drive(
        Tween(begin: const Offset(0, 1), end: Offset.zero),
      ),
      child: child,
    );
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }
}

/// Flutter only does this for dialogs that close with a tap next to them.
class _EscapeCloses extends StatelessWidget {
  final Widget child;

  const _EscapeCloses({required this.child});

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      // Receives the keys until something else is focused
      child: Focus(autofocus: true, skipTraversal: true, child: child),
    );
  }
}
