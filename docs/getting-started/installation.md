# Install the app

You also need a FlavorMate server to connect to. See [Connect to a server](connect.md).

| Platform | Minimum version | Get it from |
|----------|-----------------|-------------|
| Android  | Android 12      | [Google Play](https://play.google.com/store/apps/details?id=de.flavormate) or `.apk` from [releases](https://github.com/FlavorMate/flavormate-app/releases) |
| iOS      | iOS 17          | [App Store](https://apps.apple.com/us/app/flavormate/id6670196195) |
| macOS    | macOS 14        | [Releases](https://github.com/FlavorMate/flavormate-app/releases) (`FlavorMate.app.zip`) |
| Windows  | 64-bit          | [Releases](https://github.com/FlavorMate/flavormate-app/releases) (`flavormate-setup.exe`) |
| Web      |                 | [Host it yourself](web-app.md) |
| Linux    |                 | [Build from source](../development/build.md#linux) |

## Platform differences

Recipes, books and stories work the same everywhere. A few things depend on the platform:

|                                         | Android, iOS, macOS | Windows | Web |
|-----------------------------------------|---------------------|---------|-----|
| [Log in with a provider](connect.md#log-in-with-openid-connect) | Yes | No | No |
| Open shared links in the app            | Yes                 | No      | No  |
| Change the app icon                     | Yes                 | No      | No  |
| [Keep images on the device](../features/local-data.md) | Yes  | Yes     | No  |

On Windows, the installer adds the app for your user account only and doesn't need administrator rights.

## Beta versions

=== "Android"

    Join the beta [on your Android device](https://play.google.com/store/apps/details?id=de.flavormate) or [on the web](https://play.google.com/apps/testing/de.flavormate).

=== "iOS"

    Join the beta [on TestFlight](https://testflight.apple.com/join/yp5BtJGx).
