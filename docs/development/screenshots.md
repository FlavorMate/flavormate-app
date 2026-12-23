# Screenshots

The screenshots for the app stores, the README and this documentation come from golden tests with sample data. No server is needed.

1. Download Apple's [Product Bezels](https://developer.apple.com/design/resources/#product-bezels) and place them in `test/_resources/device_frames/insert`. The [ReadME](https://github.com/FlavorMate/flavormate-app/blob/main/test/_resources/device_frames/insert/ReadME.md) there lists the file names.
2. Optional: add OpenID Connect logos as described in the [example](https://github.com/FlavorMate/flavormate-app/blob/main/test/_resources/oidc_files/example_oidc.dart), and register them in `test/test_data/oidc/oidcs.dart`.
3. Generate the screenshots:

    ```sh
    flutter pub get
    dart run build_runner build
    flutter test --update-goldens --dart-define=testing_mode=true
    ```

4. Optional: convert them to `.webp`. This needs [ImageMagick](https://imagemagick.org).

    ```sh
    sh convertScreenshots.sh
    ```

The results are written to `metadata/`, which isn't checked in. Copy the ones you need to `docs/features/`. The README uses the same files, so keep their names.
