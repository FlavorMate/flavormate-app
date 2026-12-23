# Local data

Your recipes, books, stories and drafts are on your FlavorMate server. The app only keeps this on your device:

| Data | Where | Deleted when you log out |
|------|-------|--------------------------|
| Login tokens | Secure storage of the operating system or browser | Yes |
| Current server, theme, image mode, search history | App settings | Yes |
| Recently used servers | App settings | No |
| Downloaded images | Image cache, not in the web app | Yes |

Cached images expire after 7 days without being opened. Your operating system may delete them earlier to free up space.

The app has no offline mode, so you need a connection to your server to open recipes.

## Connections

The app connects to your FlavorMate server. It contacts other services only if you use them:

- your login provider, if you log in with OpenID Connect
- Bring!, if you add a recipe to your shopping list
- a recipe's original website or Open Food Facts, if you open the link

To identify your [sessions](account.md#sessions), the app sends its version, your device and your operating system to your server.
