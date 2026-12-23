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

WebSocket events tell providers to reload when data changes on the server. See [Server communication](server-communication.md) for details.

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

## Drafts

Recipes and stories are edited as drafts on the server. Each editor page has its own provider that watches one part of the draft. A change travels up to the draft's provider, which sends only the changed fields and reloads the draft. Text fields wait one second after the last keystroke (`UDebouncer`) and save right away when the page closes.

Drafts and published recipes use different models. `CommonRecipe` turns both into one, so the preview and the recipe page share the same widgets.

## Optional features

The server reports which features are enabled. Each one has a provider in `lib/core/config/features`, and pages use it to show or hide the feature. Import and export also check the account's permissions.

## Learn more

- [Server communication](server-communication.md): HTTP clients, login tokens, errors and live updates
- [State and storage](state-and-storage.md): providers, settings and the image cache
- [User interface](user-interface.md): shared widgets and page structure
- [Themes and app icons](appearance.md): colors and seasonal icons
- [Translations](translations.md): texts and languages
