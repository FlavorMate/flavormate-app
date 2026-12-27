# Build from source

You need:

- the [Flutter SDK](https://docs.flutter.dev/get-started/install), with Dart 3.14 or newer. CI uses the version set in the [workflow files](https://github.com/FlavorMate/flavormate-app/tree/main/.github/workflows).
- for Android: JDK 25
- for iOS and macOS: Xcode
- for Windows: Visual Studio with C++ support

```sh
git clone https://github.com/FlavorMate/flavormate-app.git
cd flavormate-app
flutter pub get
dart run build_runner build
flutter run
```

Generated code isn't checked in. Run `build_runner` again after changing providers, models or assets. Until you do, the editor shows many errors about missing files.

You also need a server to log in to. See the [server documentation](https://flavormate.github.io/flavormate-server/installation/docker/) for a local one.

## Release builds

=== "Android"

    ```sh
    flutter build apk --release
    ```

    The build needs your own keystore and a file `android/key.properties`:

    ```properties
    storeFile=/path/to/keystore.jks
    storePassword=...
    keyAlias=...
    keyPassword=...
    ```

    Never commit either of them.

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

Create a branch from `dev` and open the pull request against `dev`. It's merged into `main` for each [release](releases.md). Before opening it, run:

```sh
dart format lib test
flutter analyze
```

The analyzer already reports some older issues. Just don't add new ones.

New to the code? Start with [Architecture](architecture.md) and [Add a feature](add-a-feature.md).
