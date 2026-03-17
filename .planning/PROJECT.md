# OpenClaw Development Container

## What This Is

A development environment for building and running OpenClaw from source code in a containerized environment. This enables testing patches and modifications to OpenClaw without installing it directly on the host machine, maintaining security isolation while allowing full source-level development.

## Core Value

Developers can build OpenClaw from source with custom patches applied, run it in an isolated container, and iterate quickly by rebuilding when patches change — all without giving OpenClaw direct access to the host system.

## Requirements

### Validated

- ✓ Containerized OpenClaw deployment (from existing codebase) — existing
- ✓ amazee.ai model discovery integration — existing
- ✓ Lagoon platform deployment support — existing
- ✓ Multi-stage Docker builds — existing

### Active

- [ ] **BUILD-01**: Create separate Dockerfile for development builds (doesn't modify existing production Dockerfile)
- [ ] **BUILD-02**: Clone OpenClaw from git at specific version/tag during build
- [ ] **BUILD-03**: Support applying patches from `patches/` directory before building
- [ ] **BUILD-04**: Build OpenClaw from patched source code
- [ ] **BUILD-05**: Configure development Docker Compose service
- [ ] **BUILD-06**: Document development workflow (clone → patch → build → run)
- [ ] **BUILD-07**: Ensure patches directory structure and naming conventions
- [ ] **BUILD-08**: Handle patch application failures gracefully

### Out of Scope

- Live reloading/hot patching (requires full rebuild workflow by design)
- Mounting local source code (using git clone + patches approach instead)
- IDE integration outside container (focus is on containerized build workflow)
- Production deployment of development builds (dev builds are for testing only)

## Context

This project extends the existing OpenClaw for Lagoon infrastructure to support development workflows. The existing codebase provides a production-ready container that installs OpenClaw from npm. This development variant will:

1. Use a separate Dockerfile (e.g., `Dockerfile.dev` or `Builder.dockerfile`)
2. Clone the OpenClaw repository from GitHub at a specific tag/version
3. Apply any `.patch` files found in a `patches/` directory
4. Build OpenClaw from the patched source
5. Run the custom-built version in a container

The patches workflow allows for:
- Testing bug fixes before submitting PRs
- Experimenting with modifications
- Maintaining a set of custom patches for specific needs
- Reproducible builds with known patch sets

## Constraints

- **Security**: Must maintain container isolation (no host machine access)
- **Compatibility**: Development builds must work with existing amazee.ai integration
- **Separation**: Cannot modify existing production Dockerfile or docker-compose.yml
- **Versioning**: Must support building specific OpenClaw versions/tags
- **Patching**: Must handle patch application failures without breaking build

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Separate Dockerfile for dev builds | Keep production Dockerfile clean and stable | — Pending |
| Git clone + patches vs volume mount | Cleaner separation, reproducible builds, works with Lagoon | — Pending |
| Full rebuild on patch changes | Simpler workflow, ensures clean state | — Pending |
| Patch files in `patches/` directory | Standard convention, easy to manage | — Pending |

---
*Last updated: 2026-03-17 after initialization*
