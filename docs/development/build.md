# Build from source

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install). CI uses the version set in the [workflow files](https://github.com/FlavorMate/flavormate-app/tree/main/.github/workflows).

```sh
git clone https://github.com/FlavorMate/flavormate-app.git
cd flavormate-app
flutter pub get
dart run build_runner build
flutter run
```

Generated code isn't checked in. Run `build_runner` again after changing providers, models or assets.

## Release builds

=== "Android"

    ```sh
    flutter build apk --release
    ```

    Release signing needs your own keystore and `android/key.properties`.

=== "Web"

    ```sh
    flutter build web --wasm --release --web-content-hash --no-deprecated-js-interop
    ```

=== "Windows"

    ```sh
    flutter build windows --release
    ```

=== "iOS and macOS"

    Generate the configuration, then build and sign in Xcode:

    ```sh
    flutter build ios --config-only
    flutter build macos --config-only
    ```

## Linux

The repository has no Linux project files. Generate them once before building:

```sh
flutter create --platforms=linux .
flutter build linux --release
```

Linux isn't covered by CI.

## Contribute

Changes go to the `dev` branch, which is merged into `main` for each release. Before opening a pull request, run:

```sh
dart format lib test
flutter analyze
```
