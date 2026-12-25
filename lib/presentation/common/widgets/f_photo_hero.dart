import 'dart:math';
import 'dart:ui' as ui;

import 'package:flavormate/core/cache/provider/p_cached_image.dart';
import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a photo grow from its place on the page to the full screen and back.
class FPhotoHero extends StatelessWidget {
  /// The photo that is opened, as passed to `showFullscreenImage`.
  final String photo;

  /// The smaller version of it that is shown on the page.
  final String preview;

  final BorderRadius borderRadius;

  /// Shows [preview] and covers its whole area.
  final Widget child;

  const FPhotoHero({
    super.key,
    required this.photo,
    required this.preview,
    required this.borderRadius,
    required this.child,
  });

  /// Several pages can show the same photo, but only the one that opens it should
  /// be animated.
  static Object getTag(BuildContext context, String photo) =>
      (ModalRoute.of(context), photo);

  /// The version of [photo] that the page of [context] shows.
  static String? findPreview(BuildContext context, String photo) {
    String? preview;

    void visit(Element element) {
      if (preview != null) return;

      final widget = element.widget;
      if (widget is FPhotoHero) {
        if (widget.photo == photo) preview = widget.preview;
      } else {
        element.visitChildren(visit);
      }
    }

    ModalRoute.of(context)?.subtreeContext?.visitChildElements(visit);
    return preview;
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: getTag(context, photo),
      curve: FSpring.spatialCalm,
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      flightShuttleBuilder: (_, animation, _, _, _) => _Flight(
        animation: animation,
        preview: preview,
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }
}

/// The photo on its way. On the page it is cropped, on the full screen it isn't.
class _Flight extends ConsumerStatefulWidget {
  /// 0 on the page, 1 on the full screen. Follows the curve of the [Hero].
  final Animation<double> animation;
  final String preview;
  final BorderRadius borderRadius;

  const _Flight({
    required this.animation,
    required this.preview,
    required this.borderRadius,
  });

  @override
  ConsumerState<_Flight> createState() => _FlightState();
}

class _FlightState extends ConsumerState<_Flight> {
  late final _listener = ImageStreamListener(
    _setImage,
    // The page already shows that the photo cannot be loaded
    onError: (_, _) {},
  );

  ImageStream? _stream;
  ImageInfo? _image;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_stream != null) return;
    _stream =
        ref
            .read(pCachedImageProvider(widget.preview))
            .resolve(createLocalImageConfiguration(context))
          ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _image?.dispose();
    super.dispose();
  }

  void _setImage(ImageInfo image, bool isSynchronous) {
    _image?.dispose();
    _image = image;
    if (!isSynchronous) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FlightPainter(
        progress: widget.animation,
        image: _image?.image,
        borderRadius: widget.borderRadius,
      ),
    );
  }
}

class _FlightPainter extends CustomPainter {
  final Animation<double> progress;
  final ui.Image? image;
  final BorderRadius borderRadius;

  _FlightPainter({
    required this.progress,
    required this.image,
    required this.borderRadius,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final image = this.image;
    if (image == null) return;

    final widthScale = size.width / image.width;
    final heightScale = size.height / image.height;
    final scale = ui.lerpDouble(
      max(widthScale, heightScale),
      min(widthScale, heightScale),
      progress.value,
    )!;

    final area = Offset.zero & size;
    final photo = Rect.fromCenter(
      center: area.center,
      width: image.width * scale,
      height: image.height * scale,
    );
    final radius = BorderRadius.lerp(borderRadius, .zero, progress.value)!;

    canvas
      ..clipRRect(radius.toRRect(area.intersect(photo)))
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        photo,
        Paint()..filterQuality = .medium,
      );
  }

  @override
  bool shouldRepaint(_FlightPainter oldDelegate) =>
      image != oldDelegate.image ||
      progress != oldDelegate.progress ||
      borderRadius != oldDelegate.borderRadius;
}
