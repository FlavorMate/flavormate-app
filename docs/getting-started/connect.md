# Connect to a server

1. Open the app and enter your **Server URL**, for example `https://flavormate.example.com`. If the web app has a fixed server, the address is already filled in and can't be changed.
2. Select **Continue**.
3. Log in with your username and password, or with one of the login providers shown.

The history button on the server page lists servers you have logged in to before. To switch servers from the login page, select **Change server**.

No server yet? **Create server** opens the [server setup guide](https://github.com/FlavorMate/flavormate-server#getting-started).

## Create an account

If your server allows registration, select **Register** on the login page. Otherwise, ask an administrator to [create an account](../features/administration.md) for you.

## Log in with OpenID Connect

If your server has OpenID Connect providers configured, they appear under **Log in with**. If the provider account isn't linked to a FlavorMate account yet, the app asks for your FlavorMate username and password once to link them.

<div class="screenshots" markdown>

![Login page with OpenID Connect providers on a phone](../features/oidc/phone.webp){ loading=lazy }
![Login page with OpenID Connect providers on a tablet](../features/oidc/tablet.webp){ loading=lazy }

</div>

## Matching versions

The app compares its version with the server's:

| Difference      | Example           | Result |
|-----------------|-------------------|--------|
| Major version   | app 6.x, server 5.x | The app can't be used with this server |
| Minor version   | app 6.3, server 6.2 | The app works, but some things may not |
| Patch version   | app 6.3.7, server 6.3.1 | Fully compatible |
