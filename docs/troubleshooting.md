# Troubleshooting

## The app can't connect to the server

- Check the address, including `https://` or `http://` and the port.
- Open the address in a browser on the same device. If that fails too, the problem is the network or the server.
- `localhost` always means the device the app runs on. From a phone, use the server's hostname or IP address.
- If only the web app has this problem, check that `BACKEND_URL` is [reachable from the browser](getting-started/web-app.md#environment-variables) and that the [server allows the web app](getting-started/web-app.md#set-up-the-server).

## "The server is incompatible with this app version"

The major versions of app and server differ. Update whichever is older. See [Matching versions](getting-started/connect.md#matching-versions).

## I registered but can't log in

A new account has to be verified and enabled. The message on the login page tells you which step is missing. Open the link in the email, then ask an administrator to [enable your account](features/administration.md#new-registrations). The email link expires after a few minutes. If you missed it, register again after it has expired.

## I was logged out unexpectedly

The app logs you out if it can't renew your login. This happens if someone ended your session, the session expired, or an administrator disabled or deleted your account. Log in again. You may have to choose your theme again too.

## Login with a provider fails

The browser login has to finish within 10 minutes. Start it from the app, because the app ignores logins that it didn't start itself.

This login doesn't work in the web app. Use your username and password there. On Windows, it only works if you installed FlavorMate with the setup file.

## The recipe draft can't be previewed

The draft is missing required information. Open the sections that aren't complete yet. See [Write a recipe](features/recipe-editor.md#write-a-recipe).

## Nutrition values are missing or wrong

- After you add a product by its EAN, the server can take an hour or longer to load the values.
- With an EAN, the ingredient needs an amount and a unit that can be converted to grams. See [Add nutrition](features/recipe-editor.md#add-nutrition).

## A feature is missing

Several features must be [enabled on the server](features/index.md#features-that-depend-on-the-server). Import and export also need permission for your account.

## Changes by others don't appear

Reopen the page to load the latest content. The web app doesn't support live updates, so reload it in the browser.

## A shared link doesn't open

Links to recipes only open in the app if you're connected to the server they came from. Switch to that server and open the link again.

## Report a problem

Search the [existing issues](https://github.com/FlavorMate/flavormate-app/issues) or open a new one. Include the app and server versions, which are shown in the account dialog on the home page.
