# Administration

Administrators find **Account management** under **More** > **Administration**. It lists all accounts with their status and last activity. The filter button changes the sort order.

Select an account to see what you can do with it:

- open its profile
- view or change its picture
- enable or disable it
- set a new password
- change its roles
- delete it

You can't disable or delete your own account here, or take away your own administrator role.

## Create an account

Select the plus button and enter a display name, username, password and email address. The account can be used right away. New passwords must meet the [password rules](account.md#change-your-password).

## New registrations

If your server allows registration, people can create accounts themselves. They can only log in once the account is both:

- **Verified**: the person opened the link in the email.
- **Enabled**: an administrator enabled the account here.

## Set a new password

Tell the person the new password yourself, because no email is sent. All devices of the account are logged out, within a few minutes (5 by default).

## Change roles

| Role          | Allows                                                                 |
|---------------|------------------------------------------------------------------------|
| Administrator | Managing accounts, and editing the recipes, books and stories of others |
| Import        | [Importing recipes](import-and-export.md#import)                       |
| Export        | [Exporting recipes](import-and-export.md#export)                       |

New accounts can import and export. A change can take a few minutes to apply (5 by default) if the person is logged in.

## Disable an account

A disabled account can't log in anymore. If the person is still logged in, access ends within a few minutes (5 by default). Their recipes, books and stories stay on the server.

## Delete an account

!!! danger "Deleting an account"

    Deleting an account also deletes all of its recipes, books and stories. To keep a recipe, [change its owner](recipes.md#edit-delete-or-transfer) first.
