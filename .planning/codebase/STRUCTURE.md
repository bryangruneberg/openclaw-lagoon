# Directory Structure: OpenClaw for Lagoon

**Generated:** 2026-03-17

## Root Directory

```
/home/bryan/Projects/bryboxy-openclaw-lagoon/
├── .dockerignore              # Docker build exclusions
├── .env.example               # Environment variable template
├── .git/                      # Git repository
├── .gitignore                 # Git exclusions
├── .lagoon/                   # Lagoon-specific configuration
├── .lagoon.yml                # Lagoon deployment config
├── .opencode/                 # OpenCode CLI configuration
├── .planning/                 # GSD planning documents
├── docker-compose.yml         # Local development setup
├── Dockerfile                 # Container build definition
├── LICENSE                    # MIT License
├── opencode.json              # OpenCode provider config
└── README.md                  # Documentation
```

## Key Locations

### Configuration Files

| File | Purpose |
|------|---------|
| `Dockerfile` | Multi-stage container build definition |
| `docker-compose.yml` | Docker Compose for local development |
| `.lagoon.yml` | Lagoon platform deployment configuration |
| `.env.example` | Template for environment variables |
| `opencode.json` | OpenCode CLI provider configuration |

### Documentation

| File | Purpose |
|------|---------|
| `README.md` | Comprehensive setup and usage guide |
| `LICENSE` | MIT License |

## `.lagoon/` Directory

Contains all Lagoon-specific scripts and configuration:

```
.lagoon/
├── 05-ssh-key.sh              # SSH key setup entrypoint
├── 50-shell-config.sh         # Shell customization entrypoint
├── 60-amazeeai-config.sh      # OpenClaw configuration generator
├── amazeeai-bootstrap/        # Bootstrap files for OpenClaw
│   └── AGENTS.md              # amazee infrastructure context
├── bashrc                     # Default bash configuration
├── entrypoints.sh             # Main entrypoint orchestrator
├── fix-permissions            # Permission fix utility
├── polydock_claim.sh          # Polydock UI claim handler
├── polydock_post_deploy.sh    # Post-deploy hook (no-op)
└── ssh_config                 # SSH client configuration
```

### Entrypoint Scripts

Scripts are numbered for execution order:

| Script | Purpose | Lines |
|--------|---------|-------|
| `05-ssh-key.sh` | Configure SSH key from secrets/env | 29 |
| `50-shell-config.sh` | Custom shell prompt and welcome | 129 |
| `60-amazeeai-config.sh` | Generate OpenClaw configuration | 522 |

### Supporting Files

| File | Purpose |
|------|---------|
| `entrypoints.sh` | Sources all numbered entrypoints |
| `fix-permissions` | Fixes group permissions for OpenShift |
| `bashrc` | Minimal bashrc template |
| `ssh_config` | SSH client settings (no host checking) |
| `polydock_claim.sh` | Generates dashboard URL for Polydock |
| `polydock_post_deploy.sh` | Reserved for future use |

## `.opencode/` Directory

OpenCode CLI configuration and tooling:

```
.opencode/
├── get-shit-done/             # GSD workflow framework
│   ├── bin/                   # Utility scripts
│   ├── references/            # Reference documentation
│   ├── templates/             # Document templates
│   └── workflows/             # Workflow definitions
├── hooks/                     # OpenCode hooks
├── node_modules/              # npm dependencies
├── gsd-file-manifest.json     # GSD file tracking
├── opencode.json              # OpenCode settings
├── package.json               # npm package definition
└── settings.json              # OpenCode settings
```

## Container Runtime Structure

When running, the container has this structure:

```
/
├── bin/
│   └── fix-permissions        # Permission utility
├── etc/
│   └── ssh/
│       └── ssh_config         # SSH configuration
├── home/
│   ├── .bashrc                # Shell configuration
│   ├── .bashrc.d/             # Shell customization
│   ├── .openclaw/             # OpenClaw state (persistent)
│   │   ├── openclaw.json      # Configuration file
│   │   ├── workspace/         # Working directory
│   │   └── .ssh/              # SSH keys
│   └── .ssh/
│       └── key                # SSH private key
├── lagoon/
│   ├── bin/                   # Lagoon utilities
│   ├── entrypoints/           # Entrypoint scripts
│   │   ├── 05-ssh-key.sh
│   │   ├── 50-shell-config.sh
│   │   └── 60-amazeeai-config.sh
│   ├── entrypoints.sh         # Main entrypoint
│   └── amazeeai-bootstrap/    # Bootstrap files
├── tmp/                       # Temporary files
└── usr/
    └── local/
        └── bin/
            └── openclaw       # OpenClaw CLI
```

## Persistent Storage

**Volume Mount:** `/home/.openclaw`

Contents:
- `openclaw.json` - Generated configuration
- `workspace/` - Working directory for OpenClaw
- `.local/share/pnpm/` - pnpm global packages
- `npm/` - npm global packages
- `venvs/` - Python virtual environments
- `.ssh/` - SSH keys

## Local Development

For local development with Docker Compose:

**Mounted Volumes:**
- `./.local:/home/.openclaw` - Persistent state

**Generated Locally:**
- `.local/openclaw.json` - Configuration
- `.local/workspace/` - Working directory

## Git Configuration

**Excluded from Git:**
- `.env` / `.env.local` - Environment variables with secrets
- `.local/` - Local development state
- `node_modules/` - npm dependencies
- `.planning/` - Planning documents (configurable)

## File Naming Conventions

### Scripts

- Entrypoints: `NN-descriptive-name.sh` (numbered)
- Utilities: `descriptive-name` (no extension or .sh)
- Configuration: `descriptive-name.ext`

### Documentation

- `README.md` - Main documentation
- `AGENTS.md` - Context for AI agents
- `*.md` - Markdown documentation

### Configuration

- `.yml` / `.yaml` - YAML configuration
- `.json` - JSON configuration
- `.sh` - Shell scripts
- `.conf` / `.cfg` - Generic config

## Size Summary

| Component | Files | Primary Language |
|-----------|-------|------------------|
| Entrypoint scripts | 8 | Shell (bash/sh) |
| Configuration | 5 | YAML/JSON |
| Documentation | 3 | Markdown |
| Bootstrap | 1 | Markdown |
| Total source | ~17 | - |

This is a small, focused infrastructure project with no application code.
