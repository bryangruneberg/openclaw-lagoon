---
phase: 01-foundation-and-build-environment
plan: 01
subsystem: docker

# Dependency graph
requires:
  - phase: 01-foundation-and-build-environment
    provides: none (first plan in phase)
provides:
  - Development Dockerfile with configurable OpenClaw version
  - Lagoon entrypoint system integration
  - User setup matching production (UID 10000)
affects:
  - 01-02 (clone and build OpenClaw from source)
  - 01-03 (patch application support)
  - All development workflows

# Tech tracking
tech-stack:
  added:
    - Dockerfile.dev
    - node:22-bookworm base image
    - tini init system
  patterns:
    - Single-stage development builds
    - OpenShift-compatible permissions (UID 10000, GID 0)
    - Lagoon entrypoint orchestration
    - Production parity for development containers

key-files:
  created:
    - Dockerfile.dev - Development container definition with OPENCLAW_VERSION build arg
  modified: []

key-decisions:
  - "Use single-stage build for simplicity (vs multi-stage in production)"
  - "Include build-essential in final image for native compilation"
  - "Use /src/openclaw as working directory for source operations"
  - "Include /patches directory for future patch application (Phase 2)"

patterns-established:
  - "Build arguments for version configuration"
  - "Production parity for user/permissions (UID 10000, GID 0)"
  - "Lagoon entrypoint integration with tini"
  - "Comments explaining WHY for non-obvious choices"

requirements-completed:
  - BUILD-01
  - BUILD-02

# Metrics
duration: 4 min
completed: 2026-03-17
---

# Phase 01 Plan 01: Dockerfile.dev with Build Arguments Summary

**Development Dockerfile with configurable OpenClaw version build argument, maintaining production parity while enabling source-based development workflows.**

## Performance

- **Duration:** 4 min
- **Started:** 2026-03-18T02:00:41Z
- **Completed:** 2026-03-18T02:05:00Z
- **Tasks:** 3
- **Files modified:** 1

## Accomplishments

- Created comprehensive Dockerfile.dev (125 lines) with proper comments
- Implemented OPENCLAW_VERSION build argument with default value 2026.3.8
- Replicated production user setup (UID 10000, GID 0) for OpenShift compatibility
- Integrated full Lagoon entrypoint system (fix-permissions, entrypoints.sh, SSH config, amazee.ai config)
- Verified successful Docker builds with both default and explicit version arguments
- Established directory structure for source cloning (/src/openclaw) and patches (/patches)

## Task Commits

Each task was committed atomically:

1. **Task 1: Create Dockerfile.dev with base structure** - `49be0e7` (feat)
2. **Task 2: Add Lagoon entrypoint integration** - `1e78202` (feat)
3. **Task 3: Test build with version argument** - `c903c48` (test)

**Plan metadata:** [to be determined on final commit]

## Files Created/Modified

- `Dockerfile.dev` - Development container definition with:
  - node:22-bookworm base image
  - OPENCLAW_VERSION build argument (default: 2026.3.8)
  - System packages: git, tini, bash, curl, openssh-client, build-essential, jq, procps
  - User `openclaw` with UID 10000, GID 0 (production parity)
  - Directory structure: /src/openclaw, /patches, /lagoon/entrypoints, /home/.openclaw
  - Lagoon entrypoint scripts: fix-permissions, entrypoints.sh, 05-ssh-key.sh, 50-shell-config.sh, 60-amazeeai-config.sh, ssh_config
  - Environment variables matching production patterns
  - Port 3000 exposed
  - ENTRYPOINT with tini and Lagoon entrypoint system

## Decisions Made

1. **Single-stage build for development** - Unlike production Dockerfile which uses multi-stage, development uses single-stage for simplicity and includes build tools in the final image. Rationale: Easier debugging, ability to compile native modules if needed during development.

2. **Include /patches directory** - Created `/patches` mount point for future patch application (Phase 2). Rationale: Separates concerns - source in /src/openclaw, patches in /patches.

3. **Maintain production parity for user/permissions** - Replicated exact UID 10000, GID 0 pattern from production. Rationale: Ensures consistency, OpenShift compatibility, and permission model understanding across environments.

4. **Lagoon entrypoint integration** - Full integration of Lagoon utility scripts. Rationale: Leverages existing platform configuration for amazee.ai models, SSH keys, and shell customization.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None - all builds and verifications passed on first attempt.

## User Setup Required

None - no external service configuration required. The development container is self-contained.

### Usage

Build with default version:
```bash
docker build -f Dockerfile.dev -t openclaw-dev:latest .
```

Build with specific version:
```bash
docker build -f Dockerfile.dev --build-arg OPENCLAW_VERSION=v0.1.0 -t openclaw-dev:v0.1.0 .
```

Run interactively:
```bash
docker run -it --rm openclaw-dev:latest bash
```

## Next Phase Readiness

- ✅ Development container foundation complete
- ✅ Directory structure ready for source cloning
- ✅ Lagoon entrypoints configured
- ✅ Build argument support enables flexible versioning
- 🔄 Ready for 01-02: Clone and build OpenClaw from source
- 🔄 Ready for 01-03: Patch application support

---
*Phase: 01-foundation-and-build-environment*
*Completed: 2026-03-17*
