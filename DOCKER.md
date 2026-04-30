# Dockerized Sanskrit Heritage Platform

This repository now ships with a Docker Compose workflow that builds the OCaml-based tooling and serves it through Apache, as required by `her_plat/SETUP/INSTALL`.

## Layout

- `docker-compose.yaml` defines two services:
  - `ocaml-builder` installs OCaml 4.07, writes `SETUP/config` from the provided environment variables and runs `./configure && make` for both `zen` and `Heritage_Platform`.
  - `heritage-platform` is a stock `httpd:2.4` container that serves the generated `SITE` pages and CGI executables from host-mounted folders.
- `scripts/build-heritage.sh` is the helper invoked by the builder service; it expects the environment variables listed below and copies the compiled outputs into `./output/site` and `./output/cgi-bin`.

## Environment variables

The builder service passes the following defaults to `SETUP/config`:

```
ZENDIR=/heritage/Zen/ML/
PLATFORM=Server
TRANSLIT=VH
LEXICON=SH
DISPLAY=roma
SERVERHOST=127.0.0.1
SERVERPUBLICDIR=/var/www/html/Heritage_Platform/
SKTDIRURL=/Heritage_Platform/
CGIDIR=/var/www/cgi-bin/Heritage_Platform/
CGIBINURL=/cgi-bin/Heritage_Platform/
CGIEXT=
MOUSEACTION=CLICK
CAPTION=Dockerized Sanskrit Heritage Platform
SKTRESOURCES=/heritage/Heritage_Resources/
```

Override any of these values in `docker-compose.yaml` before you build if you need to match a different transliteration, lexicon, host, etc.

## Getting started

1. Ensure `her_plat`, `her_res`, and `zen` are checked out in the repository root.
2. Run `docker compose up --build ocaml-builder` to configure OCaml/Zen/Heritage_Platform and populate `./output/site` and `./output/cgi-bin`.
3. Start the Apache front-end with `docker compose up heritage-platform`.
4. Visit `http://localhost:8080/Heritage_Platform/` to reach the Sanskrit tools and let the CGIs call into `/usr/local/apache2/cgi-bin/Heritage_Platform`.

To rebuild after code changes, run the builder service again and restart the Apache container so it picks up new artifacts.

## Additional notes

- The builder mounts `./her_res` at `/heritage/Heritage_Resources` for the build process and also reuses that folder inside Apache so the `SKTRESOURCES` path remains consistent with `SETUP/INSTALL`.
- The `output` subfolders are bound to Apache’s `htdocs`/`cgi-bin`, making it easy to inspect generated files on the host.
- Apache’s `httpd:2.4` image already includes `mod_cgi`, which is required by `her_plat/SETUP/INSTALL:178-185`.
