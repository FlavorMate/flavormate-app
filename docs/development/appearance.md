# Themes and app icons

## How the theme is made

The whole color scheme is calculated from a single color:

```mermaid
flowchart LR
  Device["Device color"] --> Theme["pThemeProvider"]
  Custom["Chosen color"] --> Theme
  Theme --> Create["FTheme.createTheme"]
  Tone["Color mode"] --> Create
  Create --> Light["Light theme"]
  Create --> Dark["Dark theme"]
```

- `pThemeProvider` returns the device's color or the one the user chose. Without a choice, that's the device's color where it's supported, otherwise FlavorMate's green.
- The color mode (`FThemeTone`) decides how strongly the color shows.
- `BlendedColors` adds colors for success, errors, warnings and information that match the theme. Use them with `context.blendedColors`.

Light and dark mode follow the system. There is no setting for it.

## Add an event color

1. Add a value to `EventColor` in `lib/core/constants/color_constants.dart`, with its color and name.
2. Add the name to both files in `assets/l10n`, for example `color__event__winter_2026`.

The theme page lists all values by itself.

## Add an app icon

Every icon has one name that must be the same in all places, for example `Winter2026Icon`. The names below follow the existing icons.

### App

1. Put a preview picture into `assets/app-icons`, for example `winter_2026.png`, and list it under `assets` in `pubspec.yaml`.
2. Add the icon to the `AppIcon` enum in `lib/core/theme/utils/u_app_icon.dart`:

    ```dart
    winter2026('Winter2026Icon'),
    ```

3. Add its label to both files in `assets/l10n`.
4. Run `dart run build_runner build` and add a tile to `settings_app_app_icon_page.dart`.

### Android

1. Create the icon in Android Studio with **Image Asset**, named `ic_winter_2026`, including the monochrome layer.
2. Add an `activity-alias` to `AndroidManifest.xml`. Copy an existing one and change `android:name` and the icon. Keep `android:enabled="false"`.
3. Add the name to `aliases` in `MainActivity.kt`.

### iOS and macOS

Do this in both the `ios` and the `macos` folder:

1. Create the icon with Apple's Icon Composer and save it as `Winter2026Icon.icon` in the `Runner` folder.
2. Add the file to the Runner target in Xcode.
3. Add the name to `aliases` in `AppDelegate.swift`.

### Test it

Switch to the new icon and back on each platform. On iOS and macOS the app reports success even if the name is wrong, so check the icon itself.
