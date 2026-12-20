# perplexity-docker

[![CI](https://github.com/Droozee-Agency/perplexity-docker/actions/workflows/ci.yml/badge.svg)](https://github.com/Droozee-Agency/perplexity-docker/actions/workflows/ci.yml)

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
- [Continuous integration](#continuous-integration)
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

- The `Dockerfile` builds a Debian slim image with common development tooling (git, build tools, Python, Node.js, jq, ripgrep and more), creates a non-root `dev` user that matches your host UID/GID and installs the CLI with the official installer (`curl -fsSL https://releases.perplexity.ai/install.sh | sh`). The build fails if the `perplexity` command is not on `PATH`.
- The installer requires `openssl`. It verifies a SHA-256 checksum and a signature on the real installer and aborts on mismatch.
- `docker-compose.yml` mounts your project folder at `/workspace` and keeps the home directory in a named volume (`pplx-home`), so your login survives restarts.
- `entrypoint.sh` re-runs the official installer when you rebuild the image, so the home volume never keeps an outdated CLI.

## Requirements

- Docker Engine 24+ and Docker Compose v2
- Internet access to `releases.perplexity.ai`
- A Perplexity account and a browser to approve the device login

## Quick start

```bash
git clone https://github.com/Droozee-Agency/perplexity-docker.git
cd perplexity-docker
cp .env.example .env        # set PROJECT_DIR, HOST_UID and HOST_GID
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
| `HOST_UID` | `1000` | Container user ID. On Linux use `id -u` |
| `HOST_GID` | `1000` | Container group ID. On Linux use `id -g` |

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

## Continuous integration

The workflow in `.github/workflows/ci.yml` runs on every push to `main`, on pull requests, weekly (Mondays 06:00 UTC) and on demand. It:

1. Lints the Dockerfile (hadolint) and `entrypoint.sh` (shellcheck) and validates the compose file.
2. Builds the image from scratch, which also runs the official installer and checks its signature.
3. Verifies that `perplexity` is on `PATH`, that the bundled tools exist, that `/workspace` is writable and that the home volume survives a restart.

The interactive login and `perplexity connect` cannot run in CI.

## Security notes

- The container only sees the folder you mount; mount the narrowest folder you need.
- Credentials live in the `pplx-home` volume. `docker compose down -v` deletes it and logs you out.
- Never commit `.env` files, tokens or API keys.

## Troubleshooting

| Problem | Fix |
|---|---|
| `openssl is required` during build | Fixed: `openssl` is installed in the Dockerfile. Rebuild with `--no-cache` if you use an old image |
| Checksum or signature failure | Network-side problem the repo cannot fix. Retry; check for a proxy altering downloads. Do not bypass the check |
| `perplexity: command not found` | The build now fails if the CLI is missing from `PATH`. For an old image, run `docker compose build --no-cache` |
| Login lost after restart | Keep the `pplx-home` volume. `docker compose down` keeps it, `down -v` deletes it |
| CLI outdated after a rebuild | Fixed: `entrypoint.sh` refreshes the CLI in the volume on the first start after a rebuild |
| Device not listed | Run `connect` from `/workspace` and keep it running, then refresh the page |
| Project files missing or read-only | Set `PROJECT_DIR` to an absolute, existing path and `HOST_UID`/`HOST_GID` to your `id -u` / `id -g`, then rebuild |

## FAQ

**Is the container my computer?** No. Perplexity sees it as its own Linux device with access to the mounted folder and the tools in the image. To expose your whole machine, run the three CLI steps directly on the host.
