# Connect to a server

1. Open the app and enter your **Server URL**, for example `https://flavormate.example.com`. If the web app has a fixed server, the address is already filled in and can't be changed.
2. Select **Continue**.
3. Enter your username, select **Continue** and enter your password. You can also use one of the login providers shown.

The history button on the server page lists servers you have logged in to before. To switch servers from the login page, select **Change server**.

No server yet? **Create server** opens a setup guide. You can also read the [server documentation](https://flavormate.github.io/flavormate-server/installation/docker/).

## Create an account

If your server allows registration:

1. Select **Register** on the login page and enter a display name, username, email address and password. The [password rules](../features/account.md#change-your-password) apply.
2. Open the link in the email you receive. It's only valid for a few minutes, 5 by default.
3. Wait until an administrator [enables your account](../features/administration.md#new-registrations). Then you can log in.

Without registration, ask an administrator to create an account for you.

## Reset your password

If your server has password recovery enabled, enter your username, select **Continue** and then **Forgot password?**. Enter your email address and open the link you receive. This link is also only valid for a few minutes. For security reasons, the app doesn't tell you whether an account with this address exists. If no email arrives, check your spam folder and whether you entered the address of your FlavorMate account.

Otherwise, ask an administrator to [set a new password](../features/administration.md).

## Log in with OpenID Connect

If your server has OpenID Connect providers configured, they appear under **Log in with**. If the provider account isn't linked to a FlavorMate account yet, the app asks for your FlavorMate username and password once to link them. The countdown at the top shows how much time you have. Logging in with a provider doesn't create a FlavorMate account.

The login opens in your browser. The app waits for up to 10 minutes. If you close the browser without logging in, select **Cancel** in the app.

!!! note "Not available in the web app"

    The browser can't send you back to the web app after the login, so it doesn't show the providers. Use your username and password instead.

<div class="screenshots" markdown>

![Login page with OpenID Connect providers on a phone](../features/oidc/phone.webp){ loading=lazy }
![Login page with OpenID Connect providers on a tablet](../features/oidc/tablet.webp){ loading=lazy }

</div>

## Matching versions

The app compares its version with the server's:

| Difference      | Example           | Result |
|-----------------|-------------------|--------|
| Major version   | app 7.x, server 6.x | The app can't be used with this server |
| Minor version   | app 7.1, server 7.0 | The app works, but some things may not |
| Patch version   | app 7.0.2, server 7.0.1 | Fully compatible |
