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

### Environment variables

| Key           | Required | Description                       | Example               |
|---------------|----------|-----------------------------------|-----------------------|
| `BACKEND_URL` | No       | Address of your FlavorMate server | `https://example.com` |

With `BACKEND_URL` set, users can't connect to any other server.

!!! warning "Use an address the browser can reach"

    Requests to the server come from the user's browser, not from the container. Internal Docker hostnames such as `http://backend:8080` don't work.

## Web archive

1. Download `web_build.tar.gz` from the [releases](https://github.com/FlavorMate/flavormate-app/releases) page and extract it.
2. Serve the extracted `web` folder. Send unknown paths to `index.html`, as the [nginx configuration](https://github.com/FlavorMate/flavormate-app/blob/main/build_assets/docker/nginx.conf) of the Docker image does.
3. Optional: to fix the server address, write it to `assets/assets/web/backend_url.txt`.
