# Troubleshooting

## The app can't connect to the server

- Check the address, including `https://` or `http://` and the port.
- Open the address in a browser on the same device. If that fails too, the problem is the network or the server.
- `localhost` always means the device the app runs on. From a phone, use the server's hostname or IP address.
- If you host the web app, make sure `BACKEND_URL` is [reachable from the browser](getting-started/web-app.md#environment-variables).

## "The server is incompatible with this app version"

The major versions of app and server differ. Update whichever is older. See [Matching versions](getting-started/connect.md#matching-versions).

## A feature is missing

Several features must be [enabled on the server](features/index.md#features-that-depend-on-the-server).

## Changes by others don't appear in the web app

The web app doesn't support live updates. Reload the page to see new content.

## A shared link doesn't open

Links to recipes only open in the app if you're connected to the server they came from. Switch to that server and open the link again.

## Report a problem

Search the [existing issues](https://github.com/FlavorMate/flavormate-app/issues) or open a new one. Include the app and server versions, which are shown in the account dialog on the home page.
