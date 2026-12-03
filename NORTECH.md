# NORTECH Grafana fork

This fork is based on Grafana **13.3.2**. It adds NORTECH plugin distribution and frontend branding.
Grafana 13.3.2 handles empty datasource proxy routes upstream. The cloud datasource uses an empty route
to forward requests with its configured headers.

Before you begin, ensure you have the following:

- A local development environment that can build and run Grafana.
- Access to the NORTECH plugin repositories if you need to build Docker images with bundled NORTECH plugins.
- A browser extension such as [ModHeader](https://modheader.com/) so you can send the auth proxy headers required for
  local development.

## What is customized

The Alpine and Ubuntu images install NORTECH plugins and Grafana marketplace plugins. Both Grafana
HTML entry points read the same NORTECH branding settings, including the frontend service used by 13.3.2.

## Plugin installation behavior

The image build supports two plugin sources:

- **Grafana marketplace plugins:** Set `GF_INSTALL_PLUGINS` with a comma-separated list of plugins that should be
  installed by default in our instances.
- **NORTECH plugins:** Set `NORTECH_PLUGINS` with a comma-separated list of NORTECH plugins such as
  `nortech-cloud-datasource` or `nortech-edge-datasource`.

When `NORTECH_PLUGINS` is set, the custom install script downloads the latest release asset for each plugin from GitHub.
Export `NORTECH_GITHUB_TOKEN` with read access to those releases. The Make targets pass it to BuildKit as a secret.
For a direct Docker build with private plugins, pass `--secret id=NORTECH_GITHUB_TOKEN,env=NORTECH_GITHUB_TOKEN`.
For a direct build without the token, pass `--build-arg NORTECH_PLUGINS=` to keep that build in a separate cache entry.
Add `--no-cache-filter final-alpine` to refresh private plugins when a new release is available.
The runtime installer also accepts the exported variable.

## Frontend customization

The frontend supports NORTECH-specific environment variables for branding. Local examples live in `dev.env.sh`.

These variables include values such as:

- **Colors:** `NORTECH_BACKGROUND_COLOR`, `NORTECH_PRIMARY_COLOR`, and their dark-mode variants.
- **Brand assets:** `NORTECH_FONT_URL`, `NORTECH_ICON_URL`, and `NORTECH_LOGO_URL`.
- **Product name:** `NORTECH_NAME`.

## Run locally

To run the fork locally, use the following command:

```sh
source dev.env.sh && make run
```

Local auth is expected to come from auth proxy headers. Use a browser extension such as
[ModHeader](https://modheader.com/) to add the required headers to your requests, for example:

- **Email:** `X-Email`
- **Name:** `X-Name`
- **Role:** `X-Grafana-Role`

## Build the Docker image

For a native local build with the unsigned datasource mounted separately at runtime, run

```sh
GF_INSTALL_PLUGINS= NORTECH_PLUGINS= make build-docker-full DOCKER_BUILD_ARGS=--load DOCKER_IMAGE=nortech/grafana:13.3.2-test
```

To publish the AMD64 and ARM64 images to `registry.apps.nor.tech/grafana:latest`, run

```sh
make build-docker-full
```

Set these environment variables before you run the build:

- **`GF_INSTALL_PLUGINS`:** Grafana marketplace plugins that we want installed by default in our instances.
- **`NORTECH_PLUGINS`:** NORTECH plugins such as `nortech-cloud-datasource` or `nortech-edge-datasource` that we also
  want installed by default.
- **`NORTECH_GITHUB_TOKEN`:** GitHub token with permission to fetch release assets for the NORTECH plugins.

Full images include Grafana's catalog plugins for the target architecture. The edge datasource uses
the bundled PostgreSQL plugin for its TimescaleDB queries, including when a provisioned datasource
uses the legacy `postgres` type. Use the full image for edge installations.

## Useful references

If you need more background on Grafana datasource plugins and proxy auth, refer to these resources:

- [Build a data source plugin](https://grafana.com/developers/plugin-tools/tutorials/build-a-data-source-plugin)
- [Authenticate using the data source proxy](https://grafana.com/developers/plugin-tools/how-to-guides/data-source-plugins/add-authentication-for-data-source-plugins#authenticate-using-the-data-source-proxy)
