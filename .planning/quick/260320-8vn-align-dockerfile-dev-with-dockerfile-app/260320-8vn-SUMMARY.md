---
phase: quick
plan: 260320-8vn
subsystem: docker
one-liner: "Align Dockerfile.dev runtime configuration with production Dockerfile"
tags: [docker, dev-container, patches, alignment]
dependency-graph:
  requires: []
  provides: []
  affects: [Dockerfile.dev, patches/README.md]
tech-stack:
  patterns:
    - Multi-stage Docker builds
    - Lagoon entrypoint system
key-files:
  created: []
  modified:
    - Dockerfile.dev
    - patches/README.md
decisions:
  - "Keep patch/build-from-source capability intact in Dockerfile.dev"
  - "Preserve multi-stage build pattern for efficiency"
  - "Runtime behavior must match production Dockerfile exactly"
metrics:
  duration: "15 minutes"
  completed: "2026-03-20"
  task-count: 2
  file-count: 2
---

# Quick Task 260320-8vn: Align Dockerfile.dev with Dockerfile

## Summary

Reduced the structural delta between `Dockerfile` and `Dockerfile.dev` so they share identical runtime configuration. The only remaining difference is the build method: Dockerfile installs the published npm package, while Dockerfile.dev builds from source with patches applied.

## Changes Made

### Task 1: Dockerfile.dev Structure Alignment

**System Packages Added:**
- `nano` - Text editor for debugging
- `python3`, `python3-pip`, `python3-venv` - Python support for skills

**Lagoon Utility Scripts Added:**
- `COPY .lagoon/amazeeai-bootstrap /lagoon/amazeeai-bootstrap`
- `COPY .lagoon/polydock_claim.sh /lagoon/polydock_claim.sh`
- `COPY .lagoon/polydock_post_deploy.sh /lagoon/polydock_post_deploy.sh`

**Permissions Updated:**
- Added `/lagoon/polydock_claim.sh` and `/lagoon/polydock_post_deploy.sh` to chmod commands

**Environment Variables:**
- Added `XDG_DATA_HOME=/home/.openclaw/.local/share/` (was missing)
- Updated `PNPM_HOME` path to match production (`/home/.openclaw/.local/share/pnpm`)
- Updated `PATH` to include correct pnpm location

**CMD Updated:**
- Changed from `["bash"]` to `["openclaw", "gateway", "--bind", "lan"]` to match production

**Preserved:**
- Patch application logic (`apply-patches.sh`)
- Source build capability (`git clone`, `pnpm install`, `pnpm build`)
- Multi-stage build pattern (clone/patch/build in single stage)

### Task 2: Documentation Update

Added clear documentation to `patches/README.md`:
- **Purpose section**: Explains Dockerfile.dev builds from source with patches
- **Difference from Dockerfile table**: Compares package install vs source build approaches
- **Runtime parity note**: Clarifies that CMD, ENTRYPOINT, utilities, and environment are identical

## Deviations from Plan

None - plan executed exactly as written.

## Commits

| Hash | Type | Description |
|------|------|-------------|
| `9377a6d` | chore | Align Dockerfile.dev with Dockerfile structure |
| `1c1fc88` | docs | Clarify Dockerfile.dev purpose in patches README |

## Verification

- [x] Dockerfile.dev contains all the same COPY commands for Lagoon utilities as Dockerfile
- [x] Dockerfile.dev has the same environment variables as Dockerfile (especially `XDG_DATA_HOME`)
- [x] Dockerfile.dev CMD matches Dockerfile
- [x] Patch application and build-from-source capability is preserved
- [x] README clearly explains when to use Dockerfile.dev vs Dockerfile
- [x] The distinction between "install package" vs "build from source with patches" is clear

## Self-Check: PASSED

- [x] Modified files exist and contain expected changes
- [x] Commits are recorded with proper messages
- [x] No syntax errors in Dockerfile.dev
- [x] Documentation is clear and comprehensive
