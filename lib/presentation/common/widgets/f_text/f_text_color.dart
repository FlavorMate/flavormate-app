part of 'f_text.dart';

enum FTextColor {
  primary,
  surfaceContainerHighest,
  onPrimaryContainer,
  onTertiaryContainer,
  onSurface,
  onSurfaceVariant,
  disabled,
  filledButton,
  white,
  black;

  Color? getThemeColor(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isBright = Theme.of(context).brightness == Brightness.light;

    return switch (this) {
      FTextColor.primary => colorScheme.primary,

      FTextColor.surfaceContainerHighest => colorScheme.surfaceContainerHighest,

      FTextColor.onSurface => colorScheme.onSurface,

      FTextColor.onSurfaceVariant => colorScheme.onSurfaceVariant,

      // As defined by Material 3
      FTextColor.disabled => colorScheme.onSurface.withValues(alpha: 0.38),

      FTextColor.onPrimaryContainer => colorScheme.onPrimaryContainer,

      FTextColor.onTertiaryContainer => colorScheme.onTertiaryContainer,

      FTextColor.filledButton =>
        isBright ? Colors.white : colorScheme.onPrimary,

      FTextColor.white => Colors.white,

      FTextColor.black => Colors.black,
    };
  }
}
