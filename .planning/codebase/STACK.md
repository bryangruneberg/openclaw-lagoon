# Technology Stack: OpenClaw for Lagoon

**Generated:** 2026-03-17

## Overview

This is a containerized deployment of OpenClaw for the amazee.io Lagoon platform. It's a Docker-based infrastructure project with no application code - only configuration, deployment scripts, and documentation.

## Core Technologies

### Runtime Environment

| Technology | Version | Purpose |
|------------|---------|---------|
| **Node.js** | 22 (Bookworm) | Base runtime for OpenClaw application |
| **Debian** | Bookworm | Base Linux distribution |
| **Bash** | Latest | Shell scripting for entrypoints |
| **Docker** | Multi-stage builds | Containerization |

### Build Tools

| Tool | Purpose |
|------|---------|
| **npm** | Package manager for Node.js dependencies |
| **pnpm** | Package manager (required by OpenClaw skills) |
| **git** | Source control (required by npm) |

### Platform

| Platform | Integration |
|----------|-------------|
| **Lagoon** | amazee.io container orchestration platform |
| **Docker Compose** | Local development environment |
| **Polydock** | amazee.io UI integration |

## Dependencies

### NPM Packages

```
openclaw@2026.3.8          # Main application (global install)
```

### System Packages (APT)

**Core utilities:**
- `tini` - Init system for containers
- `git` - Version control
- `bash` - Shell
- `curl` - HTTP client
- `nano` - Text editor
- `openssh-client` - SSH for Git operations
- `jq` - JSON processor
- `procps` - Process utilities

**Python (for OpenClaw skills):**
- `python3`
- `python3-pip`
- `python3-venv`

### OpenClaw Configuration

| Config Element | Value |
|----------------|-------|
| Gateway Port | 3000 |
| Gateway Mode | `local` |
| Profile | `full` |
| Workspace | `/home/.openclaw/workspace` |
| State Dir | `/home/.openclaw` |

## Environment Variables

### Required

| Variable | Description |
|----------|-------------|
| `AMAZEEAI_BASE_URL` | LLM API provider base URL |
| `AMAZEEAI_API_KEY` | Authentication key for LLM API |
| `AMAZEEAI_DEFAULT_MODEL` | Default LLM model to use |

### Optional

| Variable | Description |
|----------|-------------|
| `SLACK_BOT_TOKEN` | Slack bot OAuth token |
| `SLACK_APP_TOKEN` | Slack app-level token (Socket Mode) |
| `TELEGRAM_BOT_TOKEN` | Telegram bot token |
| `DISCORD_BOT_TOKEN` | Discord bot token |
| `SSH_PRIVATE_KEY` | Git repository SSH access |
| `OPENCLAW_GATEWAY_TOKEN` | Custom gateway auth token |
| `OPENCLAW_STATE_DIR` | Override state directory |
| `OPENCLAW_WORKSPACE` | Override workspace path |

### Lagoon-Specific

| Variable | Description |
|----------|-------------|
| `LAGOON_PROJECT` | Project name |
| `LAGOON_GIT_BRANCH` | Git branch/environment name |
| `LAGOON_ENVIRONMENT_TYPE` | `production` or `development` |
| `LAGOON_ROUTES` | Comma-separated route URLs |
| `LAGOON_ROUTE` | Primary route URL |

## Files

### Build Configuration

- `Dockerfile` - Multi-stage container build
- `docker-compose.yml` - Local development orchestration
- `.lagoon.yml` - Lagoon deployment configuration
- `.dockerignore` - Docker build exclusions

### Scripts

- `.lagoon/entrypoints.sh` - Main entrypoint orchestrator
- `.lagoon/05-ssh-key.sh` - SSH key setup
- `.lagoon/50-shell-config.sh` - Shell customization
- `.lagoon/60-amazeeai-config.sh` - OpenClaw configuration generator
- `.lagoon/fix-permissions` - Permission fix utility
- `.lagoon/polydock_claim.sh` - Polydock claim handler
- `.lagoon/polydock_post_deploy.sh` - Post-deploy hook

### Configuration

- `.lagoon/ssh_config` - SSH client configuration
- `.lagoon/bashrc` - Default shell configuration
- `.env.example` - Environment variable template
- `opencode.json` - OpenCode CLI configuration

## Deployment Patterns

### Multi-Stage Docker Build

1. **Builder Stage** (`node:22-bookworm`)
   - Installs git
   - Installs OpenClaw globally (with `--ignore-scripts` to skip native builds)

2. **Runtime Stage** (`node:22-bookworm-slim`)
   - Copies OpenClaw from builder
   - Installs runtime dependencies
   - Creates non-root user
   - Configures Lagoon entrypoint system

### Key Dockerfile Features

- Runs as UID 10000 (`openclaw` user)
- Uses tini as init system
- Exposes port 3000
- Supports `EXTRA_APT_PACKAGES` build arg
- Persistent storage at `/home/.openclaw`
