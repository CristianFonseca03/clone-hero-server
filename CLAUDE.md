# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

A Docker-based deployment for a Clone Hero multiplayer game server (v1.0.0.4080). The actual server binary is downloaded from the official Clone Hero releases during image build. This repo provides the containerization, entrypoint scripting, and configuration.

## Common Commands

```bash
# Build the server image
docker-compose build

# Start game server only
docker-compose up -d

# Start game server + internet tunnel (playit.gg)
docker-compose --profile tunnel up -d

# Stop services
docker-compose down

# View server logs
docker-compose logs -f clone-hero-server

# Restart only the game server
docker-compose restart clone-hero-server
```

## Architecture

Two Docker services defined in [docker-compose.yml](docker-compose.yml):

- **clone-hero-server**: Built from [Dockerfile](Dockerfile). Downloads the `ChStandaloneServer` binary from GitHub releases, installs it at `/app/Server`, and runs it via [docker-entrypoint.sh](docker-entrypoint.sh). Exposes UDP port 14242 (configurable via `CH_PORT` in `.env`).

- **playit**: Optional internet tunnel using playit.gg agent. Shares the network stack of `clone-hero-server` (`network_mode: service:clone-hero-server`). Requires `PLAYIT_SECRET_KEY` in `.env`.

### Entrypoint behavior

[docker-entrypoint.sh](docker-entrypoint.sh) reads `config/server-settings.ini` and pipes the values (server name, password, IP, port) via stdin to the server binary — this is how the Clone Hero server accepts its initial configuration.

## Known Constraints

### Base image must stay on `debian:bullseye-slim`

The `ChStandaloneServer` binary is a self-contained .NET executable that was compiled against **OpenSSL 1.1**. Debian 12 (bookworm) ships only OpenSSL 3.x, which causes the binary to abort with `No usable version of libssl was found`. Do not upgrade the base image to bookworm or any other distro that lacks OpenSSL 1.1.

### Healthcheck uses `/proc/*/comm` instead of `pgrep`

`pgrep` (from `procps`) gets auto-removed by `apt-get purge --auto-remove` because it is installed as a dependency alongside `curl`/`unzip`. The healthcheck reads process names directly from `/proc` to avoid requiring any extra package.

## Configuration

All config lives in `config/` (volume-mounted into the container):

- **[config/server-settings.ini](config/server-settings.ini)**: Identity — `serverName`, `connectPort`, `connectip`, `connectPassword`
- **[config/settings.ini](config/settings.ini)**: Gameplay — player limits, song speed range, spectators, tick rate, optional Redis

`.env` file (not committed) should define:
- `CH_PORT` — host port to map to the container's 14242/udp (defaults to 14242)
- `PLAYIT_SECRET_KEY` — secret from playit.gg dashboard (only needed for the tunnel service)
