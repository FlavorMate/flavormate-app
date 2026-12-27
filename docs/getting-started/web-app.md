# Host the web app

The web app is a static site. Run it with the Docker image, or serve the web archive with your own web server.

## Docker

The image `ghcr.io/flavormate/flavormate-webapp` supports `amd64` and `arm64` and listens on port `8080`.

1. Create a `docker-compose.yaml`:

    === "Port mapping"

        ```yaml
        services:
          frontend:
            container_name: flavormate_webapp
            image: ghcr.io/flavormate/flavormate-webapp
            restart: unless-stopped
            environment:
              - BACKEND_URL=https://example.com
            ports:
              - 8080:8080
        ```

    === "Traefik"

        ```yaml
        services:
          frontend:
            container_name: flavormate_webapp
            image: ghcr.io/flavormate/flavormate-webapp
            restart: unless-stopped
            environment:
              - BACKEND_URL=https://example.com
            labels:
              - "traefik.enable=true"
              - "traefik.http.routers.flavormate_webapp.rule=(Host(`app.example.com`))"
              - "traefik.http.routers.flavormate_webapp.tls=true"
              - "traefik.docker.network=proxy"
              - "traefik.http.services.flavormate_webapp.loadbalancer.server.port=8080"
            networks:
              - proxy

        networks:
          proxy:
            external: true
        ```

2. Replace `https://example.com` with the address of your FlavorMate server, or remove the `environment` section to let users choose a server.
3. Start the container:

    ```sh
    docker compose up -d
    ```

The [example files](https://github.com/FlavorMate/flavormate-app/tree/main/examples) also include a health check.

### Choose a version

The [major versions of app and server must match](connect.md#matching-versions). To avoid an unexpected major update, add the major version to the image name:

```yaml
image: ghcr.io/flavormate/flavormate-webapp:7
```

| Tag               | Updates to |
|-------------------|------------|
| `latest` or none  | Every new version |
| `7`               | New 7.x versions |
| `7.0`             | New 7.0.x versions |
| `7.0.0`           | Nothing, always this version |

### Update

```sh
docker compose pull
docker compose up -d
```

Reload the page in the browser afterwards.

### Environment variables

| Key           | Required | Description                       | Example               |
|---------------|----------|-----------------------------------|-----------------------|
| `BACKEND_URL` | No       | Address of your FlavorMate server | `https://example.com` |

With `BACKEND_URL` set, users can't connect to any other server.

!!! warning "Use an address the browser can reach"

    Requests to the server come from the user's browser, not from the container. Internal Docker hostnames such as `http://backend:8080` don't work.

## Set up the server

Browsers only let the web app talk to your server under these conditions:

- **The server allows the web app's address.** Unless both share the same address, set [`FLAVORMATE_SERVER_CORS_ALLOWED_ORIGINS`](https://flavormate.github.io/flavormate-server/configuration/environment/#server) on the server, for example to `https://app.example.com`.
- **The server uses HTTPS if the web app does.** Browsers block requests from an `https://` page to an `http://` server.

## Web archive

1. Download `web_build.tar.gz` from the [releases](https://github.com/FlavorMate/flavormate-app/releases) page and extract it.
2. Serve the extracted `web` folder. Send unknown paths to `index.html`, as the [nginx configuration](https://github.com/FlavorMate/flavormate-app/blob/main/build_assets/docker/nginx.conf) of the Docker image does.
3. Serve `.mjs` files as `application/javascript` and `.wasm` files as `application/wasm`.
4. Optional: to fix the server address, write it to `assets/assets/web/backend_url.txt`.

The archive has to be served from the root of a domain, such as `https://app.example.com/`. For a subfolder, [build the web app yourself](../development/build.md#release-builds) and add `--base-href /subfolder/`.
