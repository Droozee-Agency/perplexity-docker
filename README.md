# perplexity-docker

Run the Perplexity CLI inside a Docker container and register that container as a device in Perplexity, using Docker Compose.

> **Status:** community/agency tooling. Not an official Perplexity project.

## Table of contents

- [Overview](#overview)
- [How it works](#how-it-works)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Configuration](#configuration)
- [Usage](#usage)
- [Updating](#updating)
- [Security notes](#security-notes)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)

## Overview

Perplexity's "Add device" flow asks you to run three steps in a macOS or Linux terminal:

1. Install or update the Perplexity CLI.
2. Log in with device authorization.
3. Run `perplexity connect` from your project folder, then select the device in Perplexity.

This repository packages those steps into a reproducible Docker Compose setup, so the device is an isolated Linux container instead of your host machine.

## How it works

- The `Dockerfile` builds a Debian slim image with common development tooling (git, build tools, Python, Node.js, jq, ripgrep and more), creates a non-root `dev` user and installs the CLI with the official installer (`curl -fsSL https://releases.perplexity.ai/install.sh | sh`).
- The installer requires `openssl`. It verifies a SHA-256 checksum and a signature on the real installer and aborts on mismatch.
- `docker-compose.yml` mounts your project folder at `/workspace` and keeps the home directory in a named volume (`pplx-home`), so your login survives restarts.

## Requirements

- Docker Engine 24+ and Docker Compose v2
- Internet access to `releases.perplexity.ai`
- A Perplexity account and a browser to approve the device login

## Quick start

```bash
git clone https://github.com/Droozee-Agency/perplexity-docker.git
cd perplexity-docker
cp .env.example .env        # set PROJECT_DIR to your project's absolute path
docker compose build --no-cache
docker compose up -d
docker compose exec perplexity-cli perplexity login --device-auth
docker compose exec -w /workspace perplexity-cli perplexity connect
```

Then return to Perplexity and select the device (hostname `perplexity-dev`).

## Configuration

| Variable | Default | Description |
|---|---|---|
| `PROJECT_DIR` | `./project` | Absolute host path mounted at `/workspace` |

See `.env.example`, `Dockerfile` and `docker-compose.yml` in this repository for the full configuration.

## Usage

| Task | Command |
|---|---|
| Start | `docker compose up -d` |
| Shell | `docker compose exec perplexity-cli bash` |
| Log in | `docker compose exec perplexity-cli perplexity login --device-auth` |
| Connect | `docker compose exec -w /workspace perplexity-cli perplexity connect` |
| Logs | `docker compose logs -f` |
| Stop | `docker compose down` |

To keep the connection running, change the compose command to `["perplexity", "connect"]` after logging in once.

## Updating

```bash
docker compose build --no-cache
docker compose up -d
```

## Security notes

- The container only sees the folder you mount; mount the narrowest folder you need.
- Credentials live in the `pplx-home` volume. `docker compose down -v` deletes it and logs you out.
- Never commit `.env` files, tokens or API keys.

## Troubleshooting

| Problem | Fix |
|---|---|
| `openssl is required` during build | Rebuild with `--no-cache`; `openssl` is installed in the Dockerfile |
| Checksum or signature failure | Retry; check for a proxy altering downloads. Do not bypass the check |
| `perplexity: command not found` | Make sure `PATH` includes `~/.local/bin` and `~/bin`, or rebuild |
| Login lost after restart | Ensure the `pplx-home` volume was not removed |
| Device not listed | Run `connect` from `/workspace`, then refresh the page |
| Project files missing | Check `PROJECT_DIR` is an absolute, existing path |

## FAQ

**Is the container my computer?** No. Perplexity sees it as its own Linux device with access to the mounted folder and the tools in the image. To expose your whole machine, run the three CLI steps directly on the host.
