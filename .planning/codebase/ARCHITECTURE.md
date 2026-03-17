# Architecture: OpenClaw for Lagoon

**Generated:** 2026-03-17

## System Overview

This project provides a containerized deployment of OpenClaw on the amazee.io Lagoon platform. It is an infrastructure/configuration project rather than an application codebase.

**Architecture Pattern:** Containerized microservice with platform-native integration

**Deployment Model:**
- Multi-stage Docker build
- Lagoon-orchestrated container
- Entrypoint-driven configuration
- Environment-based runtime configuration

## Component Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    Lagoon Platform                       │
│  ┌─────────────────────────────────────────────────┐   │
│  │         OpenClaw Container (Node.js 22)          │   │
│  │  ┌──────────────────────────────────────────┐   │   │
│  │  │           tini (init system)              │   │   │
│  │  │  ┌────────────────────────────────────┐  │   │   │
│  │  │  │     entrypoints.sh (orchestrator)   │  │   │   │
│  │  │  │  ┌──────────────────────────────┐  │  │   │   │
│  │  │  │  │  05-ssh-key.sh               │  │  │   │   │
│  │  │  │  │  50-shell-config.sh          │  │  │   │   │
│  │  │  │  │  60-amazeeai-config.sh       │  │  │   │   │
│  │  │  │  └──────────────────────────────┘  │  │   │   │
│  │  │  └────────────────────────────────────┘  │   │   │
│  │  │  ┌────────────────────────────────────┐  │   │   │
│  │  │  │      openclaw gateway --bind lan   │  │   │   │
│  │  │  │           (Port 3000)              │  │   │   │
│  │  │  └────────────────────────────────────┘  │   │   │
│  │  └──────────────────────────────────────────┘   │   │
│  │  ┌──────────────────────────────────────────┐   │   │
│  │  │   Persistent Volume: /home/.openclaw    │   │   │
│  │  │   - openclaw.json (config)              │   │   │
│  │  │   - workspace/                          │   │   │
│  │  │   - .ssh/key                            │   │   │
│  │  └──────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

## Entrypoint System

The container uses a layered entrypoint system for configuration:

### Execution Order

1. **tini** - Init system (PID 1)
2. **entrypoints.sh** - Sources all entrypoint scripts alphabetically
3. **Individual entrypoints:**
   - `05-ssh-key.sh` - SSH key setup
   - `50-shell-config.sh` - Shell customization
   - `60-amazeeai-config.sh` - OpenClaw configuration generator
4. **Main process** - `openclaw gateway --bind lan`

### Configuration Flow

```
Environment Variables
         ↓
   Entrypoint Scripts
         ↓
   openclaw.json (generated)
         ↓
   OpenClaw Gateway Startup
```

## Key Components

### 1. SSH Key Management (`05-ssh-key.sh`)

**Purpose:** Configure SSH access for Git operations

**Logic:**
- Checks multiple sources in priority order
- Sets proper permissions (600)
- Handles newline requirements

**Security:**
- Supports Lagoon-managed secrets
- Environment variable fallback
- Permission enforcement

### 2. Shell Configuration (`50-shell-config.sh`)

**Purpose:** Customize shell experience and display dashboard URL

**Features:**
- Branded prompt with lobster emoji 🦞
- Lagoon environment indicators
- Color-coded environments (red=production, blue=dev)
- Automatic dashboard URL generation
- Helper function for token retrieval

**Output:**
- Welcome message on shell entry
- Dashboard URL with auth token
- Environment information

### 3. OpenClaw Configuration (`60-amazeeai-config.sh`)

**Purpose:** Generate complete OpenClaw configuration from environment

**Major Functions:**

#### Model Discovery
- Queries amazee.ai `/v1/model/info` endpoint
- Discovers available models
- Maps to OpenClaw format
- Sets default model if specified

#### Gateway Token
- Auto-generates cryptographically secure token
- Supports custom token via environment
- Stores in config for persistence

#### Channel Configuration
- Configures Slack, Telegram, Discord
- Uses template variables for secrets
- Enables channels based on env vars

#### Memory Search
- Configures remote embeddings
- Sets up hybrid search
- Uses amazee.ai embeddings model

#### Workspace Bootstrap
- Copies bootstrap files
- Configures internal hooks
- Sets up amazee-specific context

## Data Flow

### Configuration Generation

```
1. Container Starts
   ↓
2. Entrypoints Execute
   - SSH key → /home/.ssh/key
   - Shell config → /home/.bashrc.d/
   - OpenClaw config → /home/.openclaw/openclaw.json
   ↓
3. OpenClaw Reads Config
   - Models, providers, channels
   - Gateway settings
   ↓
4. Gateway Starts
   - Port 3000
   - Token-based auth
```

### User Interaction

```
1. User SSH into Container
   ↓
2. Welcome Message Displayed
   - Dashboard URL with token
   - Environment info
   ↓
3. User Opens Dashboard URL
   ↓
4. User Approves Device Pairing
   - Run: openclaw devices approve <id>
   ↓
5. OpenClaw Ready for Use
```

## Security Model

### Authentication Layers

1. **Container Access** - SSH via Lagoon
2. **Dashboard Access** - Token-based (auto-generated)
3. **API Access** - amazee.ai API key
4. **Git Access** - SSH key (optional)
5. **Chat Platforms** - Platform-specific tokens

### Isolation

- Runs as non-root user (UID 10000)
- Read-only root filesystem where possible
- Persistent volume for state only
- No local LLM compilation (API-only)

### Secrets Management

- Environment variables (Lagoon UI/CLI)
- Kubernetes secrets (SSH keys)
- Runtime injection (no secrets in images)
- Token generation (not hardcoded)

## Scaling Considerations

### Single Container

- One OpenClaw instance per container
- Persistent storage for configuration
- No horizontal scaling within single instance

### Platform Scaling

- Multiple environments (dev/staging/prod)
- Independent configurations per environment
- Shared image, different runtime configs

## Extension Points

### Adding New Entrypoints

1. Create script in `.lagoon/entrypoints/`
2. Name with numeric prefix (e.g., `70-custom.sh`)
3. Make executable
4. Script sourced alphabetically after 60-*

### Custom Packages

**Build-time:**
- Use `EXTRA_APT_PACKAGES` build arg in Dockerfile

**Runtime:**
- Use persistent virtual environments: `/home/.openclaw/venvs/`
- Avoid system pip (PEP 668 restrictions)

### Additional Integrations

Add new channel integrations by extending `60-amazeeai-config.sh`:
- Check for environment variable
- Configure channel in openclaw.json
- Document in README.md
