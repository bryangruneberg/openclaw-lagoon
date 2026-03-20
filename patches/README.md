# Patches Directory

Place patch files (`.patch` or `.diff`) in this directory.
They will be applied to OpenClaw source during the Docker build.

## Purpose

This directory is used by **Dockerfile.dev** to build OpenClaw from source with custom patches applied. When you need to modify OpenClaw's behavior before the changes are merged upstream, place your patches here and build using `Dockerfile.dev`.

## Difference from Dockerfile

| Dockerfile | Dockerfile.dev |
|------------|----------------|
| Installs the published `openclaw` package from npm | Builds OpenClaw from source with patches applied |
| Uses pre-built binaries | Compiles from GitHub source at build time |
| Production-ready, stable release | Development environment with custom modifications |

**Important:** The runtime environment is identical between both images. They share the same:
- Entrypoint scripts and Lagoon utilities
- CMD (`openclaw gateway --bind lan`)
- Environment variables and configuration
- User permissions (UID 10000, GID 0)

The only difference is how OpenClaw is obtained and whether patches are applied.

## Naming Convention

Patches are applied in alphabetical order. Use numbered prefixes:

- `01-fix-typo.patch`
- `02-add-feature.patch`
- `03-config-change.diff`

## Creating Patches

1. Make changes to OpenClaw source
2. Generate patch: `git diff > ../patches/my-change.patch`
3. Place patch in this directory
4. Rebuild: `docker build -f Dockerfile.dev ...`

## Phase 2

Full patch application logic will be implemented in Phase 2.
For now, patches are copied to /patches/ in the container.
