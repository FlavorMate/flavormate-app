# Account

Select your picture on the home page to open the account dialog. From there you can:

- view, change or delete your picture
- open **My profile**, with your books, recipes and stories
- open **Manage your FlavorMate account**, with the settings below
- open **FlavorMate settings** to [personalize the app](personalization.md)
- log out
- see the app version, server version and server address

## Change your password

A password needs at least 8 characters, with an uppercase letter, a lowercase letter, a number and a special character, for example `!` or `?`. An underscore doesn't count as one.

Changing your password logs out all your other devices. They can keep access for a few minutes (5 by default).

## Change your display name

The display name is what others see, for example next to your recipes. You still log in with your username or email address.

## Change your email address

Enter the new address twice, and your current password. The address applies right away, without a confirmation email, so check it for typos. If registration or password recovery is enabled on your server, your old address gets an email about the change. The link to [reset your password](../getting-started/connect.md#reset-your-password) is sent to this address. Each address can only be used for one account.

## Dietary preference

Your preference determines the recipe of the day and the random suggestions on the home page:

| Preference | Suggests |
|------------|----------|
| Meat       | All recipes |
| Fish       | Fish, vegetarian and vegan recipes |
| Vegetarian | Vegetarian and vegan recipes |
| Vegan      | Vegan recipes |

It doesn't hide anything. You still find all recipes in lists and the search.

<div class="screenshots" markdown>

![Dietary preference on a phone](diet/phone.webp){ loading=lazy }
![Dietary preference on a tablet](diet/tablet.webp){ loading=lazy }

</div>

## Sessions

**Sessions** lists every device where you're logged in. Select a session to see its app version, device and expiry date. You can end a single session or log out all other devices. The other device can keep access for a few minutes (5 by default). To end the session on your current device, log out.

## External connections

**External connections** lists the OpenID Connect accounts linked to your FlavorMate account. You can delete a connection and link it again later. To add one, [log in with the provider](../getting-started/connect.md#log-in-with-openid-connect).

## Log out

Logging out deletes the app's [local data](local-data.md), including your theme settings and search history. Your recipes stay on the server, and the list of recent servers is kept.

## Delete your account

Select **Delete account** at the bottom of the account settings and confirm with your password. This permanently deletes your account and everything that belongs to it, such as your recipes, drafts, books and stories, also for everyone else on the server. It can't be undone. If you want to keep your recipes, [export them](import-and-export.md#export) first.

The last administrator of a server can't delete their account. If you don't know your password, ask an administrator to delete your account.
