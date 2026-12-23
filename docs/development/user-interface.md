# User interface

The app uses Material 3 Expressive. Most pages are put together from shared widgets in `lib/presentation/common`, whose names start with `F`.

## Basics

- Import Material from `package:material_ui/material_ui.dart`, not from `package:flutter/material.dart`.
- Prefer the `M3E` components from `material_3_expressive`, such as `M3EButton`, `M3EFab` and `M3ELoadingIndicator`.
- Use `Symbols` for icons, in the rounded style: `Symbols.add_rounded`.
- For buttons that only have a symbol, use `FSymbolButton`. Its `label` is what screen readers announce, and it is shown when hovering or holding the button. `M3EIconButton` alone is announced without a name. Give every `M3EFab` a `tooltip` for the same reason.
- Use the constants instead of fixed numbers: `PADDING` (16) for spacing, `BUTTON_WIDTH` (250) and `kFabHeight` (56).
- Take colors from `context.colorScheme`, so they follow the chosen [theme](appearance.md).
- Show text with `FText`, which takes its style and color from the theme.

## Page structure

Most pages are a `Scaffold` with an `FAppBar` and a `CustomScrollView`:

```dart
CustomScrollView(
  controller: _scrollController,
  slivers: [
    FConstrainedBoxSliver(
      maxWidth: FBreakpoint.mdValue,
      padding: const .all(PADDING),
      sliver: SliverMainAxisGroup(
        slivers: [
          FPageIntroductionSliver(
            shape: ShapeConstants.firstLevel,
            icon: Symbols.newsstand_rounded,
            description: context.l10n.library_page__description,
          ),
          // Content
        ],
      ),
    ),
  ],
)
```

Give the app bar the same scroll controller. Selecting the title then scrolls back to the top. If the page has a floating button, end with `FSizedBoxSliver(height: kFabHeight)`, so it doesn't cover the last entry.

| Widget | Use it for |
|--------|------------|
| `FConstrainedBoxSliver` | Limiting the width of a sliver on large screens |
| `FResponsive`, `FFixedResponsive` | The same for normal widgets, with and without scrolling |
| `FTileGroup` with `FTile` | Menus and settings |
| `FSliverList`, `FSliverGrid` | Lists that are loaded at once |
| `FLazySliverList`, `FLazySliverGrid` | Lists that load more while scrolling |
| `FLazyTable` | The same as a table |
| `FCachedImage` | Pictures from the server |

## Screen sizes

`FBreakpoint` defines the widths:

| Name | Width |
|------|-------|
| `xs` | 325   |
| `sm` | 600   |
| `md` | 900   |
| `lg` | 1200  |
| `xl` | 1536  |

`FBreakpoint.gt(context, .md)` is true from that width up, and `FBreakpoint.lt` below it.

## Loading, errors and empty lists

These widgets watch a provider and show the right state:

| Widget | Use it for |
|--------|------------|
| `FProviderPage` | A whole page that needs one value |
| `FProviderStruct` | A part of a page that needs one value |
| `FProviderState` | A list that may be empty |
| `FProviderStateSliver` | The same inside a `CustomScrollView` |

Messages are an `FEmptyMessage` with an icon from `IconConstants`:

```dart
FProviderStruct(
  provider: pRestBooksIdProvider(bookId: id),
  onError: FEmptyMessage(
    icon: IconConstants.errorIcon,
    title: context.l10n.library_item_page__on_error,
  ),
  builder: (context, book) => Text(book.label),
)
```

## Lists that load more

`FLazySliverList`, `FLazySliverGrid` and `FLazyTable` keep the pages they have loaded. When the provider reloads, for example after a change, they request these pages again and keep the scroll position.

To go back to the first page instead, for example after a new sort order:

1. Use `FOrderMixin` in the page's state.
2. Pass `orderKey` as the list's `key`.
3. Call:

    ```dart
    resetLazyList(() => ref.read(widget.pageProvider.notifier).reset());
    ```

The mixin also provides `openFilterDialog()` for sorting. Set `defaultOrderBy` and `allowedFilters`, and reset the page afterwards.

## Dialogs and messages

| Call | Result |
|------|--------|
| `openAlertDialog(context, dialog: FAlertDialog(…))` | A dialog with your content |
| `openConfirmDialog(context, title: …)` | A yes or no question. Returns `true` for yes |
| `context.showTextSnackBar(…)` | A short message |
| `context.showErrorSnackBar(…)` | The same in the error color |
| `context.showLoadingDialog()` | Blocks the page until you call `context.pop()` |

Close the loading dialog before you check the result:

```dart
context.showLoadingDialog();

final response = await ref.read(provider.notifier).deleteBook();

if (!context.mounted) return;
context.pop();

if (response.hasError) {
  context.showErrorSnackBar(context.l10n.common__save_on_error);
}
```

Many existing pages skip the `try` block, so their dialog stays open if the connection fails.
