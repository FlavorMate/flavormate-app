import 'package:flavormate/core/constants/breakpoint_constants.dart';
import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/settings/p_settings_image_mode.dart';
import 'package:flavormate/core/utils/u_font.dart';
import 'package:flavormate/core/utils/u_image.dart';
import 'package:flavormate/data/models/shared/enums/image_resolution.dart';
import 'package:flavormate/presentation/common/widgets/f_image/f_image.dart';
import 'package:flavormate/presentation/common/widgets/f_image_card.dart';
import 'package:flavormate/presentation/common/widgets/f_symbol_button.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FCarousel<T> extends ConsumerStatefulWidget {
  final double height;

  final String? title;
  final void Function() onShowAll;
  final List<T> data;
  final void Function(List<T>, int)? onTap;
  final String? Function(T, ImageResolution) coverSelector;
  final String Function(T)? labelSelector;
  final String Function(T)? subLabelSelector;
  final FImageType imageType;
  final bool loading;
  final String? error;

  const FCarousel({
    super.key,
    required this.data,
    required this.coverSelector,
    this.labelSelector,
    this.subLabelSelector,
    this.title,
    this.onTap,
    required this.onShowAll,
    this.height = 250,
    this.imageType = FImageType.secure,
    this.loading = false,
    this.error,
  });

  void Function(int)? get onTapCallback {
    if (onTap == null) {
      return null;
    } else {
      return (i) => onTap!(data, i);
    }
  }

  List<int> getCurrentLayout(FBreakpoint breakpoint, int availableItems) {
    final layout = _layouts[breakpoint]!;

    if (layout.length <= availableItems) {
      return layout;
    } else {
      if (breakpoint == FBreakpoint.xs) return [12];

      return getCurrentLayout(breakpoint.previous!, availableItems);
    }
  }

  @override
  ConsumerState<FCarousel<T>> createState() => _FCarouselState<T>();
}

class _FCarouselState<T> extends ConsumerState<FCarousel<T>> {
  @override
  Widget build(BuildContext context) {
    final imageMode = ref.read(pSettingsImageModeProvider);

    final hasTitle = widget.title?.isNotEmpty ?? false;
    final hasLabels = widget.labelSelector != null;

    // Large text needs higher rows and wider cells
    final titleHeight = UFont.scaleHeight(context, height: 40, textHeight: 32);
    final contentHeight = UFont.scaleHeight(
      context,
      height: widget.height - (hasTitle ? 40 : 48),
      textHeight: hasLabels ? 100 : 0,
    );
    final height = contentHeight + (hasTitle ? titleHeight : 48);

    if (widget.error != null) {
      return SizedBox(
        height: height,
        child: M3ECard(
          elevation: 0,
          variant: .outlined,
          child: Center(
            child: FText(widget.error!, style: .bodyMedium),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final currentBreakpoint = FBreakpoint.getCurrent(
            hasLabels
                ? constraints.maxWidth / UFont.getScale(context)
                : constraints.maxWidth,
          );
          final layout = widget.getCurrentLayout(
            currentBreakpoint,
            widget.data.length,
          );

          final resolution = UImage.getResolution(
            ref,
            context,
            imageMode,
            constraints.maxWidth,
          );

          // Subtract padding between cells
          final width = constraints.maxWidth - (layout.length * 8);

          final layoutCells = layout.fold(0, (a, b) => a + b);

          final biggestCell = width * (layout.first / layoutCells);

          return Column(
            children: [
              if (hasTitle)
                SizedBox(
                  height: titleHeight,
                  child: Row(
                    spacing: PADDING / 4,
                    children: [
                      // Large text must not push the button out of the screen
                      Flexible(
                        child: FittedBox(
                          fit: .scaleDown,
                          child: FText(
                            widget.title!,
                            style: FTextStyle.headlineSmall,
                            fontWeight: .w500,
                          ),
                        ),
                      ),
                      FSymbolButton(
                        onPressed: widget.onShowAll,
                        label: context.l10n.btn_show_more,
                        icon: const Icon(Symbols.arrow_forward_rounded),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                height: contentHeight,
                child: AnimatedSwitcher(
                  duration: const .new(milliseconds: 250),
                  child: widget.loading
                      ? const Center(
                          key: ValueKey('first'),
                          child: M3ELoadingIndicator(),
                        )
                      : M3ECarouselView.weighted(
                          key: const ValueKey('second'),
                          flexWeights: layout,
                          itemSnapping: true,
                          onTap: widget.onTapCallback,
                          // Enable when M3E Library has added expressive splash
                          enableSplash: false,
                          children: [
                            for (final item in widget.data)
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: Semantics(
                                  label: widget.labelSelector == null
                                      ? context.l10n.common__show_picture
                                      : null,
                                  child: FImageCard(
                                    label: widget.labelSelector?.call(item),
                                    subLabel: widget.subLabelSelector?.call(
                                      item,
                                    ),
                                    coverSelector: (_) => widget.coverSelector
                                        .call(item, resolution),
                                    contentWidth: biggestCell,
                                    imageType: widget.imageType,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              if (!hasTitle)
                SizedBox(
                  height: 48,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: M3EButton.text(
                      onPressed: widget.onShowAll,
                      child: Text(context.l10n.btn_show_more),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

const _layouts = {
  FBreakpoint.xs: [10, 2],
  FBreakpoint.sm: [8, 3, 1],
  FBreakpoint.md: [6, 3, 2, 1],
  FBreakpoint.lg: [5, 3, 2, 1, 1],
  FBreakpoint.xl: [4, 3, 2, 1, 1, 1],
};
