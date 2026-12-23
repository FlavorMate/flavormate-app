# Architecture

The app is written in Flutter and uses [Riverpod](https://riverpod.dev) with code generation for state management.

| Folder             | Contents |
|--------------------|----------|
| `lib/core`         | Infrastructure: HTTP clients, login, storage, navigation, theme |
| `lib/data`         | API clients, models and the providers that load data |
| `lib/presentation` | Pages by feature, and shared widgets |

## Data flow

```mermaid
flowchart LR
  Page["Page"] -->|watches| Provider["Riverpod provider"]
  Provider -->|calls| Api["ControllerApi"]
  Api -->|HTTP| Server["FlavorMate server"]
  Server -.->|WebSocket event| Provider
```

- **API clients** (`lib/data/datasources`) wrap the server's REST endpoints.
- **Providers** (`lib/data/repositories`) load data, send changes and then invalidate whatever is out of date.
- **Pages** (`lib/presentation/features`) watch providers and rebuild when they change.

WebSocket events tell providers to reload when data changes on the server.

## Startup

1. The app loads local settings, the theme and the image cache.
2. Without a saved server, it opens the server page. Without a login, it opens the login page.
3. The splash page compares the app and server versions, then loads the enabled features and units.
4. The home page opens, or the recipe from the link that started the app.

## Add a route

1. Add the path and name to `lib/core/constants/route_constants.dart`.
2. Add the page to `lib/core/navigation/routes.dart`.
3. Allow the route in `lib/core/auth/providers/p_auth_state.dart`. Otherwise the router redirects away from it.
4. Add a method to `Routes` in `lib/core/extensions/e_build_context.dart`.

## Translations

Texts are in `assets/l10n/app_en.arb` and `app_de.arb`. Add new keys to both files, then run `flutter pub get`.
