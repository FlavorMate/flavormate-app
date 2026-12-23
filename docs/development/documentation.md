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
