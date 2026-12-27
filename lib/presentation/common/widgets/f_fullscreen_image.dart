import 'package:flavormate/core/cache/provider/p_cached_image.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/theme/models/f_spring.dart';
import 'package:flavormate/core/utils/u_image.dart';
import 'package:flavormate/presentation/common/widgets/f_photo_hero.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

/// Lies above the page, so that a photo can grow out of it.
class FFullscreenImageRoute extends PageRouteBuilder<void> {
  FFullscreenImageRoute({
    required List<String> urls,
    required int index,
    required String? preview,
    required List<Object> tags,
    required super.barrierLabel,
  }) : super(
         opaque: false,
         // Lets the escape key close it
         barrierDismissible: true,
         transitionDuration: FSpring.spatialCalm.duration,
         reverseTransitionDuration: FSpring.spatialCalm.duration,
         pageBuilder: (_, _, _) => FFullscreenImage(
           urls: urls,
           index: index,
           preview: preview,
           tags: tags,
         ),
         transitionsBuilder: (_, animation, _, child) {
           // Colors are faster than the photo
           final share =
               FSpring.effects.duration.inMilliseconds /
               FSpring.spatialCalm.duration.inMilliseconds;

           return FadeTransition(
             opacity: animation.drive(
               CurveTween(
                 curve: animation.status == .reverse
                     ? Interval(1 - share, 1, curve: FSpring.effects.flipped)
                     : Interval(0, share, curve: FSpring.effects),
               ),
             ),
             child: child,
           );
         },
       );
}

class FFullscreenImage extends ConsumerStatefulWidget {
  final List<String> urls;
  final int index;

  /// A smaller version of the first photo, shown until that is loaded.
  final String? preview;

  /// Connect the photos with their places on the page, see [FPhotoHero].
  final List<Object> tags;

  const FFullscreenImage({
    super.key,
    required this.urls,
    required this.index,
    required this.preview,
    required this.tags,
  });

  @override
  ConsumerState<FFullscreenImage> createState() => _FFullscreenImageState();
}

class _FFullscreenImageState extends ConsumerState<FFullscreenImage> {
  late final PageController _controller;

  int _currentPage = 0;

  bool _isLoaded = false;

  @override
  void initState() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _controller = PageController(initialPage: widget.index);
    _controller.addListener(() {
      final num page = _controller.page ?? _controller.initialPage;

      setState(() => _currentPage = page.round());
    });

    _currentPage = widget.index;

    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.preview != null && !_isLoaded) _waitForPhoto();
  }

  Future<void> _waitForPhoto() async {
    final provider = ref.read(pCachedImageProvider(widget.urls[widget.index]));
    // An error is shown by the gallery
    await precacheImage(provider, context, onError: (_, _) {});
    if (mounted) setState(() => _isLoaded = true);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: Stack(
        fit: .expand,
        children: [
          Hero(
            tag: widget.tags[_currentPage],
            curve: FSpring.spatialCalm,
            createRectTween: (begin, end) => RectTween(begin: begin, end: end),
            child: Stack(
              fit: .expand,
              children: [
                if (widget.preview != null &&
                    !_isLoaded &&
                    _currentPage == widget.index)
                  Image(
                    image: ref.watch(pCachedImageProvider(widget.preview!)),
                    fit: .contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                PhotoViewGallery.builder(
                  backgroundDecoration: const BoxDecoration(),
                  pageController: _controller,
                  itemCount: widget.urls.length,
                  loadingBuilder: (_, chunk) =>
                      UImage.buildLoadingWidget(chunk: chunk),
                  builder: (context, index) {
                    final imageSrc = widget.urls[index];
                    final imageProvider = ref.watch(
                      pCachedImageProvider(imageSrc),
                    );

                    return PhotoViewGalleryPageOptions(
                      imageProvider: imageProvider,
                      initialScale: PhotoViewComputedScale.contained,
                      minScale: PhotoViewComputedScale.contained,
                      maxScale: 5.0,
                    );
                  },
                ),
              ],
            ),
          ),
          SafeArea(
            child: Stack(
              fit: .expand,
              children: [
                Positioned(
                  top: PADDING,
                  right: PADDING,
                  child: M3EFab(
                    size: .regular,
                    onPressed: () => context.pop(),
                    tooltip: context.l10n.btn_close,
                    icon: const Icon(Symbols.close_rounded),
                  ),
                ),
                if (widget.urls.length > 1)
                  Positioned(
                    bottom: PADDING,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: .center,
                      children: [
                        M3EButtonGroup(
                          type: .connected,
                          onSelectedIndexChanged: (index) {
                            switch (index) {
                              case 0:
                                previousPage();
                                return;
                              case 1:
                                nextPage();
                                return;
                            }
                          },
                          actions: [
                            M3EButtonGroupAction(
                              decoration: getDecoration(_currentPage > 0),
                              enabled: _currentPage > 0,
                              tooltip: context.l10n.btn_previous,
                              icon: const Icon(Symbols.arrow_back_rounded),
                            ),
                            M3EButtonGroupAction(
                              decoration: getDecoration(
                                _currentPage < widget.urls.length - 1,
                              ),
                              enabled: _currentPage < widget.urls.length - 1,
                              tooltip: context.l10n.btn_next,
                              icon: const Icon(Symbols.arrow_forward_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  M3EButtonDecoration getDecoration(bool enabled) {
    return M3EButtonDecoration(
      backgroundColor: .all(
        enabled
            ? context.colorScheme.primaryContainer
            : Color.lerp(
                context.colorScheme.primaryContainer,
                Colors.grey,
                0.75,
              ),
      ),
      foregroundColor: .all(
        enabled
            ? context.colorScheme.onPrimaryContainer
            : Color.lerp(
                context.colorScheme.onPrimaryContainer,
                Colors.grey,
                0.25,
              ),
      ),
    );
  }

  void previousPage() {
    if (_currentPage > 0) {
      setState(() => _currentPage--);
      _controller.springToPage(context, _currentPage);
    }
  }

  void nextPage() {
    if (_currentPage < widget.urls.length - 1) {
      setState(() => _currentPage++);
      _controller.springToPage(context, _currentPage);
    }
  }
}
