# Translations

The app is available in English and German. All texts are in `assets/l10n`, with English in `app_en.arb` as the template.

## Add or change a text

1. Add the text to both files. Start the key with the page or widget it belongs to, followed by two underscores:

    ```json
    "library_page__on_empty": "You haven't created any books yet.",
    ```

2. Run `flutter pub get`.
3. Use it with `context.l10n.library_page__on_empty`.

For a text with a value, describe the placeholder as well. Numbers can have a singular and a plural:

```json
"tags_page__recipe_counter": "{count, plural, =1{1 recipe} other{{count} recipes}}",
"@tags_page__recipe_counter": {
  "placeholders": {
    "count": {
      "type": "int",
      "example": "0"
    }
  }
}
```

It becomes a function: `context.l10n.tags_page__recipe_counter(book.recipeCount)`.

## Which language is used

The app takes the first of the device's preferred languages that it supports. If there is none, it uses German, because Flutter falls back to the first supported language in alphabetical order.

The app also sends the language with its requests. The server uses it for categories and units, for example. Recipes and stories are shown in the language they were written in.

## Add a language

!!! warning "The server has to support the language first"

    The server rejects requests with a language it doesn't know. It also needs the translated categories and units. Open an issue in the [server repository](https://github.com/FlavorMate/flavormate-server/issues) before you start.

1. Copy `app_en.arb`, for example to `app_fr.arb`, and translate the texts.
2. Add the language's own name, such as `lang_fr`, to all files.
3. Add it to `lib/data/models/shared/enums/language.dart` and run `dart run build_runner build`. Without this step, the app fails as soon as it contacts the server.
4. Add a date format to `yyyyMMdd` in `lib/core/extensions/e_date_time.dart`.
5. Add an Open Food Facts address to `launchOFF` in the editor's nutrition dialog.
6. Add the language to the iOS and macOS projects in Xcode, under **Project** > **Info** > **Localizations**.
7. Optional: add a group for [screenshots](screenshots.md) in the new language.
