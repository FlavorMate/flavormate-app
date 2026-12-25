# Releases

## Branches

| Branch            | Purpose |
|-------------------|---------|
| `dev`             | Current work. Pull requests go here, including weekly dependency updates from Dependabot |
| `main`            | The released state. Changes arrive from `dev` by pull request |
| `v*` tags         | Mark a release and start its build |
| `nightly` tag     | The state of `dev` in the latest nightly build. GitHub moves it, so don't change it yourself |

Every push to a branch other than `main` runs the test workflow, which runs the flow tests and builds the app for Android, web and Windows. The iOS and macOS apps are only built on `dev` or when you start the workflow by hand, because GitHub has few macOS runners. The workflow doesn't run the analyzer or the screenshot tests, so [run those yourself](build.md#contribute).

## Order of the jobs

Nothing is built before the flow tests or the version check have passed. GitHub shows both flows in one graph, because they share a workflow, and skips the jobs that don't belong to the current one.

A push to a branch, where only `dev` runs the jobs marked with `*`:

```text
flow-tests ─┬─► build-android ─┬─► publish-android*   Google Play
            ├─► build-webapp ──┼─► publish-webapp*    Docker
            ├─► build-windows ─┤
            ├─► build-macos* ──┴─► publish-nightly*   GitHub pre-release
            └─► build-ios*
```

`build-ios` and `build-macos` upload to TestFlight themselves. `publish-nightly` waits for all builds except iOS, and also runs if the macOS build failed. If you start the workflow by hand on another branch, the iOS and macOS apps are built too, but not uploaded.

A push of a `v*` tag, where the builds publish the apps themselves:

```text
check-version ─┬─► build-android ─┬─► create-release   GitHub release
               ├─► build-ios ─────┤
               ├─► build-macos ───┤
               ├─► build-webapp ──┤
               └─► build-windows ─┘
```

The flow tests don't run for tags, so check that they passed on `dev` before.

## Dev builds

If the flow tests pass, a push to `dev` also publishes the apps for testing:

- Android to the internal track on Google Play
- iOS and macOS to TestFlight
- the web app as Docker image with the tag `dev`
- all files except the iOS app to the pre-release `nightly` on GitHub, which is replaced every time. The macOS app is missing there if its build failed

Use them with the server's Docker image `dev`. They replace an installed release of the app.

## Publish a release

1. Check that `version` in `pubspec.yaml` on `dev` is higher than the last release. Otherwise, or if the tag has a different version, the release stops before the build.
2. Open a pull request from `dev` to `main` and merge it.
3. Tag the merge commit and push the tag:

    ```sh
    git switch main
    git pull
    git tag v7.0.1
    git push origin v7.0.1
    ```

4. When the build has finished, release the new versions in Google Play Console and App Store Connect. The workflow only uploads them for testing.
5. On `dev`, raise `version` in `pubspec.yaml` before the next push, for example from `7.0.1` to `7.0.2`. Apple rejects dev builds of a version that is already in the App Store.

!!! note "Build numbers"

    The stores expect a higher build number with every upload. GitHub's run number of `test-workflow.yaml` is used for it, and the number after the plus in `pubspec.yaml` is ignored. Releases start from the same workflow, so they share the counter with the dev builds. Don't rename the file, because that restarts the counter.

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

The steps are in `.github/workflows/build-workflow.yaml`, which `test-workflow.yaml` calls for `v*` tags. The store uploads use [fastlane](https://fastlane.tools), configured in the `android`, `ios` and `macos` folders. The Windows installer is built with [Inno Setup](https://jrsoftware.org/isinfo.php) from `build_assets/windows`.

## Build a fork

The release build needs these repository secrets:

| Platform      | Secrets |
|---------------|---------|
| Android       | `ANDROID_KEYSTORE` and `ANDROID_KEY_PROPERTIES`, both Base64-encoded, and `ANDROID_CONSOLE_JSON` |
| iOS and macOS | `MATCH_GIT_BASIC_AUTHORIZATION`, `MATCH_PASSWORD`, `APP_STORE_CONNECT_API_KEY_KEY`, `APP_STORE_CONNECT_API_KEY_KEY_ID`, `APP_STORE_CONNECT_API_KEY_ISSUER_ID` |

The web and Windows builds need none.
