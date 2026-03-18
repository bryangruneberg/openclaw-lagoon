---
phase: 01-foundation-and-build-environment
plan: 03
subsystem: docker

# Dependency graph
requires:
  - phase: 01-foundation-and-build-environment
    provides: Dockerfile.dev base structure, user setup, Lagoon entrypoints
provides:
  - pnpm installation with store configuration
  - Build dependency installation via pnpm
  - patches/ directory with documentation
  - Build-ready Dockerfile.dev
affects:
  - 01-04 (patch application logic)
  - All development workflows using pnpm

# Tech tracking
tech-stack:
  added:
    - pnpm (via npm global install)
    - pnpm store at /home/.local/share/pnpm-store
  patterns:
    - Global npm package installation in Docker
    - pnpm store directory configuration
    - Build-time dependency installation

key-files:
  created:
    - patches/.gitkeep - Empty patches directory placeholder
    - patches/README.md - Patch usage documentation
  modified:
    - Dockerfile.dev - Added pnpm configuration and install step

key-decisions:
  - "Use npm to install pnpm globally, then configure store location"
  - "Install dependencies during Docker build for ready-to-use containers"
  - "Place pnpm store in /home/.local/share/pnpm-store for persistence"

patterns-established:
  - "Global tool installation: Use npm -g, configure, create directories with proper ownership"
  - "Build-time validation: Run pnpm install during build to verify environment"
  - "Directory documentation: Include README.md explaining usage conventions"

requirements-completed:
  - BUILD-04

# Metrics
duration: 3 min
completed: 2026-03-18
---

# Phase 01 Plan 03: Build Dependencies and pnpm Configuration Summary

**pnpm installation with store configuration at /home/.local/share/pnpm-store, OpenClaw dependency installation during Docker build, and patches/ directory with developer documentation.**

## Performance

- **Duration:** 3 min
- **Started:** 2026-03-18T02:06:16Z
- **Completed:** 2026-03-18T02:09:22Z
- **Tasks:** 4
- **Files modified:** 2 (1 modified, 2 created)

## Accomplishments

- Enhanced pnpm installation with store configuration and directory creation
- Added pnpm install step to Dockerfile.dev for build-time dependency installation
- Created patches/ directory with .gitkeep for git tracking
- Added patches/README.md with naming conventions and usage instructions
- Updated Dockerfile.dev header with usage examples and documentation references

## Task Commits

Each task was committed atomically:

1. **Task 1: Add pnpm installation to Dockerfile.dev** - `ff67017` (feat)
2. **Task 2: Add build dependency installation step** - `6b460e3` (feat)
3. **Task 3: Create patches directory placeholder** - `5495491` (feat)
4. **Task 4: Final build verification and documentation** - `6689cb5` (feat)

**Plan metadata:** [to be determined on final commit]

## Files Created/Modified

- `Dockerfile.dev` - Enhanced with:
  - pnpm installation with store configuration (`pnpm config set store-dir`)
  - pnpm store directory creation with proper ownership
  - pnpm install step for OpenClaw dependencies
  - pnpm --version verification
  - Updated header with usage examples
- `patches/.gitkeep` - Empty placeholder ensuring patches/ is tracked by git
- `patches/README.md` - Documentation including:
  - Naming convention (numbered prefixes for alphabetical ordering)
  - Patch creation workflow
  - Reference to Phase 2 for full implementation

## Decisions Made

1. **Use npm to install pnpm** - Installed pnpm via `npm install -g pnpm` rather than corepack or standalone installer. Rationale: npm is already available in node:22-bookworm base image, simplest approach.

2. **Configure pnpm store location** - Set store to `/home/.local/share/pnpm-store` using `pnpm config set`. Rationale: Explicit location ensures consistency and enables proper volume mounting if needed.

3. **Install dependencies during Docker build** - Added `RUN pnpm install` in Dockerfile rather than at runtime. Rationale: Creates ready-to-use container, validates build environment works, faster container startup.

4. **Document patch conventions** - Created README explaining alphabetical ordering with numbered prefixes. Rationale: Establishes conventions early for consistent patch management in Phase 2.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None - all tasks completed successfully on first attempt.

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

Verify pnpm works:
```bash
docker run --rm openclaw-dev:latest pnpm --version
```

## Next Phase Readiness

- ✅ pnpm installed and configured
- ✅ pnpm store directory created with proper permissions
- ✅ OpenClaw dependencies installed during build
- ✅ patches/ directory ready for patch files
- ✅ Build environment fully configured
- 🔄 Ready for 01-04: Patch application logic (if exists) or Phase 2
- 🔄 Ready for actual OpenClaw builds with `pnpm ui:build` and `pnpm build`

---
*Phase: 01-foundation-and-build-environment*
*Completed: 2026-03-18*
