# Patches Directory

Place patch files (`.patch` or `.diff`) in this directory.
They will be applied to OpenClaw source during the Docker build.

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
