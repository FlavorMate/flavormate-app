# Flow tests

Flow tests use the app like a person does: they log in, create a recipe, lose the connection and try again. There is one file for each area in `test/flows`. They start the whole app with a simulated server, so no device and no real server is needed.

```sh
flutter pub get
dart run build_runner build
flutter test test/flows
```

To run a single flow, add its name:

```sh
flutter test test/flows --plain-name 'Deleting a draft'
```

Every flow also fails if the app

- causes an error that isn't handled,
- keeps showing the loading dialog, or
- sends something the real server doesn't understand.

## See every step

```sh
flutter test test/flows --dart-define=flow_report=true
```

This writes a picture of every step to `build/flow_report`. `findings.txt` next to the pictures lists small touch targets, buttons without a name for screen readers, and texts that are cut off. These don't fail a test, because not all of them are mistakes.

## Add a flow

```dart title="test/flows/edit_recipe_flow_test.dart"
testFlow('Deleting a draft', (app) async {
  await app.createDraft();
  await app.enterCommon('Soup');
  await app.back();
  await app.tap(Symbols.delete_rounded);
  await app.tap(app.l10n.btn_yes);
  await app.step('Deleted');

  expect(app.server.drafts, isEmpty);
});
```

- `app.tap()` takes a text, an icon or a finder and scrolls to it if necessary.
- `app.sees()` checks what is on the screen. `app.finds()` also scrolls to it.
- `app.beside()` finds an icon in the same row as a text, for example for deleting it.
- `app.step()` checks for errors and adds a picture to the report.
- `app.wait()` lets time pass, for example until typed text is saved.
- `startAt` decides whether the flow starts with the first start, the login or the home page.
- `looks` repeats the flow with other devices and settings, such as a tablet, dark mode in German, or a small phone with large text.
- `prepare` changes the server before the app starts.

Dialogs of the device are simulated as well: `app.preparePhoto()` and `app.files` choose what is picked next, and `app.savedFiles`, `app.shared` and `app.openedUrls` contain what left the app.

Use `app.server` to look at the saved data or to cause problems:

```dart
app.server.online = false;
app.server.failNext('PUT /v3/recipe-drafts/{id}');
app.server.endAllSessions();
```

If a flow fails because of a mistake in the app that can't be fixed right away, describe it with `knownBug`. The flow is then skipped, unless you add `--dart-define=known_bugs=true`. Remove `knownBug` together with the mistake.

## The simulated server

`test/flows/support/simulated_server.dart` keeps accounts, recipes, books, stories and everything else in memory. If a flow needs a request it doesn't support yet, the test fails and names it. Add it to `_handlers`.

All requests and answers are compared with `test/_resources/server/openapi.yaml`. This is a copy of [`docs/api/openapi.yaml`](https://github.com/FlavorMate/flavormate-server/blob/dev/docs/api/openapi.yaml) from the server. Replace it when the API changes. The description covers names and types, but not every rule of the server, so also try important changes with a real server.
