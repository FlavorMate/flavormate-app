# Releases

## Branches

| Branch            | Purpose |
|-------------------|---------|
| `dev`             | Current work. Pull requests go here, including weekly dependency updates from Dependabot |
| `main`            | The released state. Changes arrive from `dev` by pull request |
| `v*` tags         | Mark a release and start its build |

Every push to a branch other than `main` runs the test workflow, which builds the app for all platforms without publishing anything. It doesn't run the analyzer or the screenshot tests, so [run those yourself](build.md#contribute).

## Publish a release

1. On `dev`, raise `version` in `pubspec.yaml`, for example from `7.0.0+149` to `7.0.1+150`. The number after the plus is the build number, and the stores expect it to increase every time.
2. Open a pull request from `dev` to `main` and merge it.
3. Tag the merge commit and push the tag:

    ```sh
    git switch main
    git pull
    git tag v7.0.1
    git push origin v7.0.1
    ```

4. When the build has finished, release the new versions in Google Play Console and App Store Connect. The workflow only uploads them for testing.

!!! warning "The major version belongs to the server"

    The app refuses to work with a server that has a different major version. Only raise it together with the [server](https://github.com/FlavorMate/flavormate-server).

## What the build publishes

| Platform | Published to | Attached to the GitHub release |
|----------|--------------|--------------------------------|
| Android  | Google Play, internal track | `app-release.apk`, `app-release.aab` |
| iOS      | TestFlight | |
| macOS    | TestFlight | `FlavorMate.app.zip`, notarized |
| Web      | Docker image for `amd64` and `arm64` | `web_build.tar.gz` |
| Windows  | | `flavormate-setup.exe` |

A tag such as `v7.0.1` creates the image tags `7.0.1`, `7.0`, `7` and `latest`. The release notes are generated from the merged pull requests.

The steps are in `.github/workflows/build-workflow.yaml`. The store uploads use [fastlane](https://fastlane.tools), configured in the `android`, `ios` and `macos` folders. The Windows installer is built with [Inno Setup](https://jrsoftware.org/isinfo.php) from `build_assets/windows`.

## Build a fork

The release build needs these repository secrets:

| Platform      | Secrets |
|---------------|---------|
| Android       | `ANDROID_KEYSTORE` and `ANDROID_KEY_PROPERTIES`, both Base64-encoded, and `ANDROID_CONSOLE_JSON` |
| iOS and macOS | `MATCH_GIT_BASIC_AUTHORIZATION`, `MATCH_PASSWORD`, `APP_STORE_CONNECT_API_KEY_KEY`, `APP_STORE_CONNECT_API_KEY_KEY_ID`, `APP_STORE_CONNECT_API_KEY_ISSUER_ID` |

The web and Windows builds need none.
