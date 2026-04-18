# Clone Hero Server — Docker Setup

Self-hosted [Clone Hero](https://clonehero.net/) multiplayer server running in Docker, with optional internet tunneling via [playit.gg](https://playit.gg/).

## Requirements

- [Docker](https://docs.docker.com/get-docker/) & [Docker Compose](https://docs.docker.com/compose/install/)
- _(Optional)_ A [playit.gg](https://playit.gg/) account + secret key for public internet access

## Quick Start

```bash
# Clone the repo
git clone https://github.com/CristianFonseca03/clone-hero-server.git
cd clone-hero-server

# Build the image (downloads the server binary)
docker-compose build

# Start the game server
docker-compose up -d
```

The server will be listening on **UDP port 14242** by default.

## Configuration

### Server identity — `config/server-settings.ini`

| Key | Description | Default |
|-----|-------------|---------|
| `serverName` | Name shown in the server browser | `Mi Servidor Clone Hero` |
| `connectPort` | UDP port the server listens on | `14242` |
| `connectip` | Bind address (`0.0.0.0` = all interfaces) | `0.0.0.0` |
| `connectPassword` | Password to join (leave empty for no password) | _(empty)_ |

### Gameplay — `config/settings.ini`

| Key | Description | Default |
|-----|-------------|---------|
| `maxplayers` | Maximum connected players | `4` |
| `minrequiredplayers` | Players needed to start a song | `1` |
| `maxspectators` | Maximum spectators allowed | `4` |
| `onlyhostchoosesongs` | Restrict song selection to host only | `0` |
| `servertickrate` | Server update rate (Hz) | `30` |
| `lowsongspeed` / `maxsongspeed` | Allowed song speed range (%) | `50` / `250` |
| `clientremovesongs` | Allow clients to remove songs from queue | `0` |
| `songsperclient` | Max songs each client can add | `3` |

### Environment variables — `.env`

Create a `.env` file in the project root (not committed):

```env
# Host port mapped to the server's UDP 14242 (default: 14242)
CH_PORT=14242

# Secret key from playit.gg dashboard (only needed for internet tunneling)
PLAYIT_SECRET_KEY=your_secret_key_here
```

## Internet Access via playit.gg

By default the server is only reachable on your local network. To expose it to the internet without port-forwarding:

1. Sign up at [playit.gg](https://playit.gg/) and create a UDP tunnel on port 14242.
2. Copy your secret key into `.env`:
   ```env
   PLAYIT_SECRET_KEY=your_secret_key_here
   ```
3. Start both services using the `tunnel` profile:
   ```bash
   docker-compose --profile tunnel up -d
   ```
   The `playit` container shares the server's network stack and tunnels traffic automatically. It starts only after the game server passes its health check.

## Architecture

```
docker-compose.yml
├── clone-hero-server         # Game server container (always started)
│   ├── Dockerfile            # Downloads CloneHero binary v1.0.0.4080
│   ├── docker-entrypoint.sh  # Reads config/server-settings.ini → stdin → server
│   └── config/               # Volume-mounted configuration
│       ├── server-settings.ini
│       └── settings.ini
│
└── playit                    # Optional internet tunnel (profile: tunnel)
    └── (network_mode: service:clone-hero-server)
```

The entrypoint script reads values from `server-settings.ini` and pipes them via stdin to the Clone Hero server binary — this is how the server accepts its startup configuration.

## Useful Commands

```bash
# Start game server only
docker-compose up -d

# Start game server + internet tunnel
docker-compose --profile tunnel up -d

# View live server logs
docker-compose logs -f clone-hero-server

# Restart only the game server (e.g. after config change)
docker-compose restart clone-hero-server

# Stop everything
docker-compose down
```

## Server Version

Clone Hero Standalone Server **v1.0.0.4080-final** (linux-x64)
