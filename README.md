# FlavorMate

<p align="center">
    <img src="assets/icons/logo_transparent.png" alt="FlavorMate logo" height="64px">
</p>

FlavorMate is your personal, self-hosted, open-source recipe management app, available on iOS, macOS, Android, Windows
and as a web application. You can also build it from source for
Linux, after [generating the Linux project files](docs/development/build.md#linux). Organize your culinary creations by categorizing
and tagging them to suit your needs. Whether you’re crafting a recipe from scratch or importing one from the web,
FlavorMate makes it easy.

Stuck on what to cook or bake? Let FlavorMate inspire you with the Recipe of the Day or choose a dish at random. For
those following vegetarian or vegan lifestyles, simply set your preference in your profile, and you'll receive recipes
tailored just for you.

> [!TIP]
> This is the repository for the FlavorMate frontend, which is written in Flutter.<br>
> For the backend, please visit [this repository](https://github.com/FlavorMate/flavormate-server).

## Features & Screenshots

<details>
<summary>OIDC</summary>

### OIDC

FlavorMate supports OpenID Connect authentication. [^1]

<img src="docs/features/oidc/phone.webp" alt="OIDC phone screenshot" height="200px">
<img src="docs/features/oidc/tablet.webp" alt="OIDC tablet screenshot" height="200px">

</details>

<details>
<summary>Dashboard</summary>

### Dashboard

Get inspired by a selection of your recipes.

- Let FlavorMate choose a list of random recipes for you to cook or bake
- See a list of highlighted recipes that are chosen once a day
- Get all the newest recipes

<img src="docs/features/dashboard/phone.webp" alt="Dashboard phone screenshot" height="200px">
<img src="docs/features/dashboard/tablet.webp" alt="Dashboard tablet screenshot" height="200px">

</details>

<details>
<summary>Search</summary>

### Search

Search for and filter by recipes, books, authors, tags and categories

<img src="docs/features/search/phone.webp" alt="Search phone screenshot" height="200px">
<img src="docs/features/search/tablet.webp" alt="Search tablet screenshot" height="200px">

</details>

<details>
<summary>Recipe view</summary>

### Recipe view

Manage your recipes in a beautiful and easy way.

- Add all your recipes to your [bring!](https://getbring.com) shopping list[^1]
- Rate recipes and share them with friends[^1]
- See nutritional information

<img src="docs/features/recipe/phone-1.webp" alt="Recipe phone screenshot" height="200px">
<img src="docs/features/recipe/tablet-1.webp" alt="Recipe tablet screenshot" height="200px">
<br>
<img src="docs/features/recipe/phone-2.webp" alt="Recipe phone screenshot" height="200px">
<img src="docs/features/recipe/tablet-2.webp" alt="Recipe tablet screenshot" height="200px">
<br>
<img src="docs/features/recipe/phone-3.webp" alt="Recipe phone screenshot" height="200px">
<img src="docs/features/recipe/tablet-3.webp" alt="Recipe tablet screenshot" height="200px">

</details>

<details>
<summary>Guided cooking</summary>

### Guided cooking

Guided cooking gives you step-by-step directions to cook the recipe.

<img src="docs/features/guided-cooking/phone.webp" alt="Guided cooking phone screenshot" height="200px">
<img src="docs/features/guided-cooking/tablet.webp" alt="Guided cooking tablet screenshot" height="200px">

</details>

<details>
<summary>Library</summary>

### Library

Create a book and save your favorite recipes

- You can create books and share them with other users
- You can subscribe to public books and get inspired

<img src="docs/features/library/phone.webp" alt="Library phone screenshot" height="200px">
<img src="docs/features/library/tablet.webp" alt="Library tablet screenshot" height="200px">

</details>

<details>
<summary>Recipe editor</summary>

### Recipe editor

Easily create or edit your recipes.

- Create a recipe from scratch or scrape a recipe from a website
- Add nutritional information or use [Open Food Facts](https://world.openfoodfacts.org)[^1]
- Multiple drafts can be created
- Drafts are autosaved

<img src="docs/features/editor/phone.webp" alt="Editor phone screenshot" height="200px">
<img src="docs/features/editor/tablet.webp" alt="Editor tablet screenshot" height="200px">

</details>

<details>
<summary>Diet preference</summary>

### Diet preference

Choose your diet preference and get your preferred recipes. You can choose between `meat`, `fish`, `vegetarian` and
`vegan`.

<img src="docs/features/diet/phone.webp" alt="Diet phone screenshot" height="200px">
<img src="docs/features/diet/tablet.webp" alt="Diet tablet screenshot" height="200px">

</details>

<details>
<summary>Theme</summary>

### Theme

Adapt the app to your liking by choosing your favorite color.

- Choose a color you like
- Let the app use your device color (Android, macOS and Windows)

<img src="docs/features/theme/phone.webp" alt="Theme phone screenshot" height="200px">
<img src="docs/features/theme/tablet.webp" alt="Theme tablet screenshot" height="200px">

</details>

<details>
<summary>Import / Export</summary>

### Import / Export

You can import and export recipes to different formats.

A list of currently available plugins can be
found [here](https://github.com/FlavorMate/flavormate-server#import--export-plugins).

#### Import:

<img src="docs/features/import-export/phone-1.webp" alt="Import overview page phone screenshot" height="200px">
<img src="docs/features/import-export/tablet-1.webp" alt="Import overview page tablet screenshot" height="200px">
<br>
<img src="docs/features/import-export/phone-2.webp" alt="Import detail page phone screenshot" height="200px">
<img src="docs/features/import-export/tablet-2.webp" alt="Import detail page tablet screenshot" height="200px">

#### Export:

<img src="docs/features/import-export/phone-3.webp" alt="Export overview page phone screenshot" height="200px">
<img src="docs/features/import-export/tablet-3.webp" alt="Export overview page tablet screenshot" height="200px">
<br>
<img src="docs/features/import-export/phone-4.webp" alt="Export detail page phone screenshot" height="200px">
<img src="docs/features/import-export/tablet-4.webp" alt="Export detail page tablet screenshot" height="200px">

</details>

## Getting Started

<details>
<summary>Android</summary>

Get FlavorMate from the [Google Play Store](https://play.google.com/store/apps/details?id=de.flavormate)

You can join the public beta:

- [Apply on Android](https://play.google.com/store/apps/details?id=de.flavormate)
- [Apply on the Web](https://play.google.com/apps/testing/de.flavormate)

---

You can also download the `.apk` file from the [releases](https://github.com/FlavorMate/flavormate-app/releases) page.
</details>
<br>
<details>
<summary>iOS</summary>

FlavorMate is available on the [Apple App Store](https://apps.apple.com/us/app/flavormate/id6670196195).

You can join the public beta:

- [Apply on TestFlight](https://testflight.apple.com/join/yp5BtJGx)

</details>
<br>
<details>
<summary>Web</summary>

You can self-host your FlavorMate web app with docker.

Download the `docker-compose.yaml` and `.env` file template from
the [example page](https://github.com/FlavorMate/flavormate-app/tree/main/examples)

---

If you don't want to use Docker you can download the web archive from
the [releases](https://github.com/FlavorMate/flavormate-app/releases) page and host it with a web server.

---

#### Environment Variables

To permanently bind your frontend to your backend url, add the `BACKEND_URL` entry to your docker environment.

> The user will then no longer be able to connect to other FlavorMate servers.<br>
> This improves the user experience and increases security.

| Key         | Required | Description                        | Example               | Default |
|-------------|----------|------------------------------------|-----------------------|---------|
| BACKEND_URL | No       | The url of your FlavorMate backend | `https://example.com` | `null`  |

</details>

## Build Project

Follow these steps to build the app locally:

1. Install and configure Flutter SDK
2. Run `flutter pub get` to fetch all dependencies
3. Run `dart run build_runner build` to generate necessary code
4. Run `flutter run` to run the app

## Generate Screenshots

1. Install and configure Flutter SDK
2. Download the [Product Bezels](https://developer.apple.com/design/resources/#product-bezels) and place them in
   `test/_resources/device_frames/insert`. (See [ReadME.md](test/_resources/device_frames/insert/ReadME.md))
3. *(Optional)* insert OIDC Logos as base64 encoded images in
   `test/_resources/oidc_files` ([see example](test/_resources/oidc_files/example_oidc.dart)) and add them
   to [oidcs.dart](test/test_data/oidc/oidcs.dart)
4. Run `flutter pub get` to fetch all dependencies
5. Run `dart run build_runner build` to generate necessary code
6. Run `flutter test --update-goldens --dart-define=testing_mode=true` to generate screenshots
7. *(Optional)* Run `convertScreenshots.sh` to convert and downscale the screenshots to use in this GitHub ReadME

[^1]: Feature must be enabled on the server
