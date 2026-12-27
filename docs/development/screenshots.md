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

To generate a single screenshot, add its name:

```sh
flutter test --update-goldens --dart-define=testing_mode=true --plain-name 'Screenshot ENG: 2_library'
```

Without `--update-goldens`, the tests compare the app with your existing images. If those are outdated, the tests fail even though nothing is broken.

## Add a screenshot

1. Create a test case in `test/test_cases` that extends `TC`. It lists the provider overrides and the page to show:

    ```dart title="test/test_cases/tc_02_library_page.dart"
    class TC02LibraryPage extends TC {
      const TC02LibraryPage({required super.locale, required super.assets});

      @override
      List<Override> get overrides => [
        pRestAccountsSelfProvider.overrideWithBuild(
          (ref, it) => AccountFulls.aThenus,
        ),
        // One override for every provider that would contact the server
      ];

      @override
      void run() {
        screenshot(
          '2_library',
          const MainTestLayout(activeIndex: 1, child: LibraryPage()),
        );
      }
    }
    ```

2. Take the data from `test/test_data`, or add it there.
3. Register the case in `test/screenshots_test.dart`, in both the English and the German group.

Each case runs for a phone, a tablet and a laptop.
