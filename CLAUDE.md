# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

FlavorMate is a self-hosted recipe manager. This repo is the Flutter frontend (iOS, macOS, Android, Windows, web); the backend lives in [flavormate-server](https://github.com/FlavorMate/flavormate-server).

## Commands

```sh
flutter pub get                       # also generates L10n into lib/generated/l10n
dart run build_runner build -d        # required before the first run and after changing annotated code
flutter run
flutter analyze
dart format lib test

# Web release build as done in CI
flutter build web --wasm --release --web-content-hash --no-deprecated-js-interop
```

Generated code (`*.g.dart`, `*.mapper.dart`, `lib/generated/`) is gitignored. Re-run build_runner after touching `@riverpod` providers, `@MappableClass`/`@MappableEnum` models, or assets (flutter_gen).

### Tests

There are flow tests, which use the whole app with a simulated server, and golden screenshot tests, which produce the store/README screenshots. There are no unit tests. CI runs the flow tests on every push except to `main`, but neither the screenshot tests nor the analyzer.

```sh
flutter test test/flows                                       # about a minute
flutter test test/flows --plain-name 'Deleting a draft'       # single flow
flutter test test/flows --dart-define=flow_report=true        # pictures and UX findings in build/flow_report
flutter test test/flows --dart-define=known_bugs=true         # also run flows skipped because of a known bug
```

- With `testing_mode`, all flow tests are skipped, because it disables the back button.
- `test/flows/support/simulated_server.dart` replaces the connection through `pHttpClientAdapterProvider`. It checks each request and answer against `test/_resources/server/openapi.yaml`, a copy of `docs/api/openapi.yaml` in flavormate-server. Update the copy when the server API changes.
- Don't use `pumpAndSettle`: loading indicators never stop. `FlowApp.settle()` waits for requests instead.

Screenshot tests:

```sh
# Regenerate all screenshots
flutter test --update-goldens --dart-define=testing_mode=true

# Single case ("Screenshot ENG:" / "Screenshot DE:", then the case name, optionally "for <device>")
flutter test --dart-define=testing_mode=true --plain-name 'Screenshot ENG: 2_library'
```

- Goldens are written to `metadata/`, which is gitignored. Without up-to-date local goldens, a comparison run fails with pixel diffs, so a failure does not by itself indicate a regression. Failed runs leave images in `test/failures/`, which is not ignored.
- Generating them needs Apple's Product Bezels in `test/_resources/device_frames/insert` (see the ReadME there).
- `testing_mode` sets `kIsTest`, which some widgets use to change their rendering.
- Each `test/test_cases/tc_*.dart` extends `TC` and renders a page with overridden providers and data from `test/test_data`. Changing a provider that a covered page uses usually means updating its overrides; new cases are registered in `test/screenshots_test.dart` for both locales.

## Architecture

Layers under `lib/`: `core` (infrastructure), `data` (API clients, models, providers), `presentation` (pages and widgets). State management is Riverpod with code generation.

### Data flow

1. **`data/datasources`**: `*ControllerApi` classes extend `ControllerApi`, a Dio wrapper. A failed request with a JSON error body becomes `ApiResponse.error`; other failures (e.g. connection errors) are rethrown. Reads usually unwrap `response.data!`; mutations return the `ApiResponse` so the UI can check `hasError`.
2. **`data/repositories`**: Riverpod notifiers (not repository classes). `build()` fetches; methods perform mutations and then invalidate themselves and related providers by hand.
3. **`presentation/features/<feature>`**: pages watch those providers directly, or through a page-level provider in the feature's `providers/` folder that combines several of them (e.g. `PRecipesItemPage`).

Models in `data/models` use dart_mappable. `data/models/local` holds client-only models such as `CommonRecipe`, which gives the recipe view one shape for different recipe sources.

Pagination: list providers take a `pageProviderId` and watch `pPageableStateProvider(pageProviderId)` for the current page. IDs come from the `PageableState` enum; `pageSize: -1` requests everything.

Live updates: `data/repositories/features/websockets` providers are watched inside REST providers' `build()` so that server events trigger a refetch. Websockets are intended to be disabled on web, because auth headers aren't supported there.

### Server connection and auth

The user picks the server at runtime (`pSPCurrentServerProvider`). On web it can be pinned through `assets/web/backend_url.txt`, which the Docker entrypoint fills from `BACKEND_URL`.

Three Dio providers in `core/apis/rest`:
- `pDioPublicProvider`: no auth (login, version, features)
- `pDioPrivateProvider`: attaches the access token, refreshes it on 401 and logs out after repeated failure
- `pDioAuthProvider(token)`: explicit bearer token (refresh, logout, OIDC login)

Token refresh must go through `PAuthHeader`, which ensures only one refresh runs at a time; refresh tokens rotate.

### Startup

`_EagerInitialization` in `main.dart` waits for the core async providers (shared preferences, theme, package info, image cache, backend URL), which is why they can be read synchronously elsewhere. `SplashPage` then compares app and server versions and preloads server features and units. A **major** version mismatch blocks the app, so the version in `pubspec.yaml` is functionally tied to the server's.

Optional server functionality (import/export, share, ratings, stories, Bring!, ...) is gated by the `pFeature*Provider`s in `core/config/features`, which require `pServerFeaturesProvider` to be loaded.

### Adding a route

Four places need to change:
1. `core/constants/route_constants.dart`: path and name
2. `core/navigation/routes.dart`: the GoRoute
3. `AuthState.allowedPaths` in `core/auth/providers/p_auth_state.dart`: otherwise the router redirects away
4. The `Routes` class in `core/extensions/e_build_context.dart`: navigation method, called as `context.routes.xyz()`

## Conventions

- Prefixes: providers `P*` in `p_*.dart` (`PRest*` REST, `PSP*` shared preferences, `PSS*` secure storage), shared widgets `F*`, extensions `E*` in `e_*.dart`, static utilities `U*` in `u_*.dart`. Notifier `PRestBooks` generates `pRestBooksProvider`.
- Import Material from `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`. Use `material_3_expressive` (`M3E*`) components, `Symbols.*` icons and the shared `F*` widgets in `presentation/common`. For buttons that only have a symbol, use `FSymbolButton` instead of `M3EIconButton`, which screen readers announce without a name; give every `M3EFab` a `tooltip`.
- Always use `package:flavormate/...` imports in `lib`. The code uses Dart dot shorthands (`.authenticated`, `const .all(PADDING)`).
- Localized strings live in `assets/l10n/app_en.arb` (template) and `app_de.arb`; add keys to both, named `<page>__<key>`, and access them via `context.l10n`.
- Seasonal app icons are switched through the `flavormate/icon` method channel. Adding one touches `UAppIcon`, the app icon settings page, `pubspec.yaml` assets, and the native Android, iOS and macOS projects.

## Branches

Work lands on `dev` and is merged into `main` by PR as a release. Pushes to any branch except `main` run the flow tests and the test builds; Apple builds only run on `dev` or when the workflow is started by hand. Pushing a `v*` tag builds and deploys the release.

If the flow tests pass, a push to `dev` also publishes to TestFlight, the internal track on Google Play, the web app's Docker tag `dev` and the GitHub pre-release `nightly`, which is replaced every time.

- The run number of `test-workflow.yaml` is the build number, and the one in `pubspec.yaml` is ignored. Releases start from the same workflow, which calls `build-workflow.yaml`, so that they share the counter. Don't rename `test-workflow.yaml`: that restarts the counter, and the stores reject lower numbers.
- Raise the version in `pubspec.yaml` on `dev` right after a release: Apple rejects builds of a version that is already in the App Store.
