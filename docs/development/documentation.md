# Documentation

This site is built with [Zensical](https://zensical.org) from the Markdown files in `docs/`. The configuration, including the navigation, is in `zensical.toml`.

1. Install Zensical in a virtual environment:

    ```sh
    python3 -m venv .venv
    source .venv/bin/activate
    pip install zensical
    ```

2. Start a preview at <http://localhost:8000>:

    ```sh
    zensical serve
    ```

3. Before committing, check the build:

    ```sh
    zensical build --clean --strict
    ```

New pages must be added to `nav` in `zensical.toml`.

## Writing

- Describe what people can do, not how the code does it. Technical details belong under **Development**.
- Write labels in bold and exactly as they appear in the English app. You find them in `assets/l10n/app_en.arb`.
- Say so if something depends on the server, the platform or being an administrator.
- Name known problems where people run into them, and remove the note once the problem is fixed.
- Settings and features of the server are documented in the [server documentation](https://flavormate.github.io/flavormate-server/). Link to it instead of repeating it.

## Pictures

Put phone and tablet pictures side by side with this block:

```html
<div class="screenshots" markdown>

![Library on a phone](library/phone.webp){ loading=lazy }
![Library on a tablet](library/tablet.webp){ loading=lazy }

</div>
```

[Screenshots](screenshots.md) explains how to create them.
