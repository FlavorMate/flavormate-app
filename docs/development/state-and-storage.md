# State and storage

## Providers

The first letters of a provider show what it does:

| Prefix  | Purpose | Folder |
|---------|---------|--------|
| `PRest` | Loads and changes data on the server | `lib/data/repositories` |
| `PSocket` | Receives live updates | `lib/data/repositories/features/websockets` |
| `PFeature` | Tells if an optional feature is enabled | `lib/core/config/features` |
| `PSP`   | Reads and writes app settings | `lib/core/storage/shared_preferences` |
| `PSS`   | Reads and writes secure storage | `lib/core/storage/secure_storage` |
| `P`     | Everything else | |

Three things differ from what you may expect:

- **Failed providers aren't retried.** Riverpod's automatic retry is turned off in `main.dart`. A provider stays in its error state until something invalidates it.
- **Providers are discarded when no widget uses them.** Only a few services stay in memory with `keepAlive`, such as the HTTP clients, the login and the units. Don't use it for data that belongs to a page.
- **Some values are always ready.** The app waits for the settings, the theme, the package info, the image cache and the fixed server address before it shows the first page. After that you can read `pSPProvider` with `requireValue`. The same is true for the server's features after the splash page.

## Fill a form from a provider

Text fields need the stored value once, but must not be overwritten while someone types. Two helpers do that in `initState`:

| Helper | Calls you |
|--------|-----------|
| `ref.listenOnce(provider, …)` | Once, with the first value |
| `URiverpod.listenManual(ref, provider, …)` | With every new value, but not while loading or after an error |

## Save a draft

The recipe and story editors save every change with `setForm()`, which only sends the changed fields. `PSaveState` sends the changes one after another and shows whether they are saved.

If a change can't be saved, it is sent again after the next successful one, unless a newer value replaced it. This is right for text fields, which still show what was typed. Pass `retry: false` for changes that the user repeats, such as adding, deleting or moving something. Otherwise they would be done twice.

## App settings

Settings are stored with [shared_preferences](https://pub.dev/packages/shared_preferences). Each one has a key in `SPKey` and a provider of its own:

```dart title="p_settings_image_mode.dart"
@riverpod
class PSettingsImageMode extends _$PSettingsImageMode {
  String get _key => SPKey.SettingsImageMode.name;

  @override
  ImageMode build() {
    final sp = ref.watch(pSPProvider).requireValue;

    return sp.getEnum(_key, ImageMode.values) ?? ImageMode.Scale;
  }

  void set(ImageMode value) {
    final sp = ref.read(pSPProvider).requireValue;

    sp.setEnum(_key, value);

    ref.invalidateSelf();
  }
}
```

Keys and enum values are stored by name. If you rename one, users lose that setting and get the default again.

Logging out deletes all settings except the list of recent servers. To keep another one, change `PSP.clear()`.

## Login tokens

`PSSJwt` keeps the tokens in [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage). Never put tokens or passwords into the app settings.

The login state follows from the tokens. `PAuthState` is `authenticated` as soon as there are any, and the router then opens or closes the matching pages. To log someone in or out, use `PAuth` instead of changing the storage yourself. It also remembers the server and clears the local data. How tokens are refreshed is described in [Server communication](server-communication.md#token-refresh).

## Image cache

`PCachedImageManager` stores downloaded images on the device, except on the web:

- The list of images is a [sembast](https://pub.dev/packages/sembast) database in the app's support folder.
- The images are files in the temporary folder, so the operating system may delete them at any time. The app then downloads them again.
- An image is kept for 7 days after it was last shown. Older ones are deleted when the app starts.

The full address including the resolution identifies an image. A changed picture therefore needs a new address, and the last part of the address must be unique, because it becomes the file name. The server ensures both by giving every upload its own ID.
