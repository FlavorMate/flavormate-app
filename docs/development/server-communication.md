# Server communication

The [server's API documentation](https://flavormate.github.io/flavormate-server/api/) describes the endpoints. This page covers the app's side.

## HTTP clients

There are three [dio](https://pub.dev/packages/dio) clients in `lib/core/apis/rest`:

| Provider | Authentication | Used for |
|----------|----------------|----------|
| `pDioPublicProvider` | None | Login, server version, enabled features |
| `pDioPrivateProvider` | Access token | Everything after login |
| `pDioAuthProvider(token)` | The given token | Token refresh, logout, OpenID Connect |

The default timeout is 5 seconds for the public client and 15 seconds for the others. Uploads may take 2 minutes, and import and export 5 minutes.

## Token refresh

```mermaid
sequenceDiagram
  participant P as Provider
  participant H as PAuthHeader
  participant S as Server
  P->>H: Request needs a token
  alt Token valid for more than 1 minute
    H-->>P: Current token
  else Token about to expire
    H->>S: Refresh
    S-->>H: New access and refresh token
    H-->>P: New token
  end
  P->>S: Request
```

Every refresh replaces the refresh token, so two refreshes at the same time would invalidate each other. Always go through `PAuthHeader`, which runs only one at a time. If the server rejects the refresh token, the user is logged out. After other errors, such as a lost connection, the login is kept and the next request tries again.

## Errors

API clients extend `ControllerApi`:

- `post`, `put` and `delete` don't throw if a request fails. They return an `ApiResponse` with `hasError` set. If the error doesn't come from FlavorMate, it's an `UnknownApiError`, with status code 0 if there was no answer at all.
- `get` only does this for JSON errors from the server. Any other failure, such as a timeout, is thrown as a `DioException`, so that the provider changes to its error state.

## Dates

The server sends times in UTC. `DateTime.formatter` converts them to local time, so always use it to show dates.

## Pagination

List providers take a `pageProviderId` and watch `pPageableStateProvider` with that id for the current page. `FLazySliverList` and `FLazySliverGrid` load the next page when the user reaches the end.

- Add new ids to the `PageableState` enum. Two lists with the same id share their page.
- To load everything at once, use `pageSize: -1`.
- The requested page starts at 0, but `currentPage` in the server's answer starts at 1.
- After changing the sort order or the data, [reset the list](user-interface.md#lists-that-load-more).

## Live updates

The app opens WebSocket connections to tell providers when to reload:

| Endpoint | Reloads |
|----------|---------|
| `v3/websocket/common` | Recipes, stories and the recipe of the day |
| `v3/websocket/book/<id>` | A single book |

`LiveConnection` keeps them open. The server closes a connection when its access token expires, so the app opens the next one about 45 seconds earlier. If a connection is lost, it's opened again, and the providers reload once because messages aren't repeated. If the server answers with 403 or 404, for example because a book was deleted, the app doesn't try again.

The access token is sent as a header. Browsers don't allow that, so live updates aren't available on the web.

## Images

`pCachedImageProvider` loads images with the access token and caches them on disk, except on the web. Widgets request a size that fits the space they have:

| Resolution | Shape |
|------------|-------|
| `P…` | Square |
| `W…` | 16:9 |
| `S…` | Original proportions, scaled |
| `Original` | Original file |

## Links

Shared recipes open the app with a link like this:

```text
flavormate://open?server=<address>&type=recipe&id=<id>&token=<token>
```

All four values are required, and `server` must match the current server. Slashes at the end don't matter.

The address scheme `flavormate` is registered on Android, iOS and macOS, and by the installer on Windows. Browsers can't pass such links to the web app. Logging in with OpenID Connect uses the same scheme, so it has the same limits.
