# Coding Conventions: OpenClaw for Lagoon

**Generated:** 2026-03-17

## Shell Scripting Standards

### Style Guide

**Shebang:**
```bash
#!/bin/sh
```
Use `/bin/sh` for POSIX compatibility unless bash-specific features required.

**Set Options:**
```bash
set -e  # Exit on error
```

### Naming Conventions

**Variables:**
- UPPERCASE for environment variables
- lowercase for local variables
- __prefix for private/temp variables (e.g., `__oc_temp`)

```bash
# Environment
AMAZEEAI_BASE_URL="https://..."

# Local
config_path="/home/.openclaw/openclaw.json"

# Private/temp
__oc_token=""
```

**Functions:**
- lowercase with underscores
- Descriptive names
- `__` prefix for internal helpers

```bash
__oc_get_token() {
  # implementation
}
```

### Script Structure

```bash
#!/bin/sh
set -e

# Comments explain WHY, not WHAT
mkdir -p /home/.ssh

# Error handling with checks
if [ -f /home/.ssh/key ]; then
  chmod 600 /home/.ssh/key
fi
```

### Quoting

**Always quote variables:**
```bash
# Good
echo "$VARIABLE"

# Bad
echo $VARIABLE
```

**Exception:** When explicitly wanting word splitting (rare).

### Conditionals

**Use `[` for POSIX compatibility:**
```bash
# Good (POSIX)
if [ -n "$VAR" ]; then
  ...
fi

# OK for bash (not used here)
if [[ $VAR == "value" ]]; then
  ...
fi
```

**String comparisons:**
```bash
# Empty check
if [ -z "$VAR" ]; then

# Non-empty check
if [ -n "$VAR" ]; then

# Equality
if [ "$VAR" = "value" ]; then
```

### Error Handling

**Exit on error:**
```bash
set -e
```

**Explicit error messages:**
```bash
if ! response=$(curl ...); then
  echo "[script-name] Error: Failed to fetch" >&2
  exit 1
fi
```

**Logging prefix:**
```bash
echo "[script-name] Message"
```

## Dockerfile Conventions

### Structure

```dockerfile
# Stage naming
FROM image:tag AS stage-name

# Multi-stage build pattern
FROM node:22-bookworm AS builder
# ... build steps ...

FROM node:22-bookworm-slim
# ... runtime steps ...
COPY --from=builder ...
```

### Ordering

1. Base image
2. Build arguments
3. Install system packages
4. Create users/groups
5. Copy files
6. Set permissions
7. Environment variables
8. Expose ports
9. Entrypoint/CMD

### Comments

Explain WHY for non-obvious choices:
```dockerfile
# Skip postinstall scripts to avoid native compilation
# (node-llama-cpp requires build tools we don't need for API-only)
RUN npm install -g --ignore-scripts openclaw@${OPENCLAW_VERSION}
```

### Layer Optimization

**Group related commands:**
```dockerfile
# Good - single layer
RUN apt-get update && apt-get install -y \
    package1 \
    package2 \
    && rm -rf /var/lib/apt/lists/*

# Bad - multiple layers
RUN apt-get update
RUN apt-get install -y package1
RUN apt-get install -y package2
```

## Configuration File Conventions

### YAML (.yml/.yaml)

- 2-space indentation
- No tabs
- Quote strings with special characters

```yaml
service:
  build:
    context: .
    dockerfile: Dockerfile
```

### JSON

- 2-space indentation
- Trailing commas: NO (JSON standard)
- Consistent key ordering (alphabetical or logical)

```json
{
  "key1": "value1",
  "key2": "value2"
}
```

### Environment Files

```bash
# Comments with #
# Section headers

# Required variables
KEY1=value

# Optional variables
# KEY2=value
```

## Documentation Conventions

### README Structure

1. Title and description
2. Features
3. Prerequisites
4. Installation (numbered steps)
5. Configuration
6. Architecture/technical details
7. Support

### Code Comments

**Shell scripts:**
```bash
# Brief explanation of complex logic
if [ condition ]; then
  # ...
fi
```

**Functions:**
```bash
# Brief description of function purpose
function_name() {
  ...
}
```

### Markdown

- Use ATX headers (`#` not underlines)
- Fenced code blocks with language
- Tables for structured data
- Consistent spacing

## Naming Patterns

### Files

| Pattern | Example | Purpose |
|---------|---------|---------|
| `NN-name.sh` | `60-amazeeai-config.sh` | Entrypoints (ordered) |
| `name.sh` | `entrypoints.sh` | Regular scripts |
| `name` | `fix-permissions` | Utilities |
| `.name` | `.env.example` | Hidden/config files |
| `name.md` | `README.md` | Documentation |
| `name.yml` | `.lagoon.yml` | YAML config |
| `name.json` | `opencode.json` | JSON config |

### Variables

| Pattern | Example | Purpose |
|---------|---------|---------|
| `UPPER_CASE` | `AMAZEEAI_API_KEY` | Environment variables |
| `lower_case` | `config_path` | Local variables |
| `__lower_case` | `__oc_token` | Private/temporary |

### Functions

| Pattern | Example | Purpose |
|---------|---------|---------|
| `verb_noun()` | `configure_gateway()` | Action functions |
| `__verb_noun()` | `__oc_get_token()` | Private helpers |
| `is_condition()` | `is_production()` | Boolean checks |
| `has_feature()` | `has_amazeeai_config()` | Feature checks |

## Error Message Format

```
[script-name] Severity: Message

Examples:
[amazeeai-config] Error: Failed to fetch models
[amazeeai-config] Warning: Default model not found
[ssh-key] Info: Using Lagoon-managed key
```

## Code Organization

### Entrypoint Scripts

Each entrypoint is self-contained:
- Single responsibility
- Clear logging
- Idempotent where possible
- Exit codes: 0 for success, non-zero for failure

### Configuration Generation

The `60-amazeeai-config.sh` follows this pattern:
1. Define paths and constants
2. Load existing config or template
3. Configure individual components (functions)
4. Sanitize and validate
5. Write config file
6. Log completion

## Anti-Patterns to Avoid

### Shell

- Don't use `bash` when `sh` suffices
- Don't use `eval` with user input
- Don't hardcode secrets
- Don't assume file exists (check first)
- Don't use backticks (use `$()` instead)

### Dockerfile

- Don't use `latest` tag
- Don't run as root unnecessarily
- Don't store secrets in layers
- Don't forget to clean up (`rm -rf /var/lib/apt/lists/*`)

### General

- Don't mix concerns in single script
- Don't duplicate logic across scripts
- Don't hardcode paths that could be configurable
- Don't ignore errors silently
